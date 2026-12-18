import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final email = TextEditingController();
  final weight = TextEditingController();
  final height = TextEditingController();

  String gender = 'Male';
  String? imageUrl;
  File? imageFile;
  DateTime? dob;

  bool loading = true;
  bool saving = false;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        await user.reload();
        email.text = FirebaseAuth.instance.currentUser?.email ?? '';

        final doc = await FirebaseFirestore.instance
            .collection('user_profiles')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data()!;

          name.text = data['name'] ?? '';
          mobile.text = data['mobile'] ?? '';
          weight.text = data['weight']?.toString() ?? '';
          height.text = data['height']?.toString() ?? '';
          gender = data['gender'] ?? 'Male';
          imageUrl = data['imageUrl'];

          if (data['dateOfBirth'] != null) {
            dob = (data['dateOfBirth'] as Timestamp).toDate();
          }
        }
      } catch (e) {
        message('Unable to load profile.');
      }
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> selectImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );

      if (picked != null) {
        setState(() => imageFile = File(picked.path));
        await uploadImage();
      }
    } catch (e) {
      message('Unable to select image.');
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                selectImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                selectImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> uploadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || imageFile == null) return;

    setState(() => uploading = true);

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images/${user.uid}.jpg');

      await ref.putFile(imageFile!);
      imageUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .set({'imageUrl': imageUrl}, SetOptions(merge: true));

      if (mounted) {
        message('Profile picture updated!');
      }
    } catch (e) {
      if (mounted) {
        message('Unable to upload image. Check Firebase Storage.');
      }
    }

    if (mounted) setState(() => uploading = false);
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (date != null) setState(() => dob = date);
  }

  Future<void> saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      message('Please login first.');
      return;
    }

    if (name.text.isEmpty ||
        mobile.text.isEmpty ||
        email.text.isEmpty ||
        weight.text.isEmpty ||
        height.text.isEmpty ||
        dob == null) {
      message('Please fill in all fields.');
      return;
    }

    final newWeight = double.tryParse(weight.text);
    final newHeight = double.tryParse(height.text);
    final newEmail = email.text.trim();

    if (newWeight == null || newHeight == null ||
        newWeight <= 0 || newHeight <= 0) {
      message('Enter valid weight and height.');
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(newEmail)) {
      message('Enter a valid email address.');
      return;
    }

    setState(() => saving = true);

    try {
      if (newEmail.toLowerCase() !=
          (user.email ?? '').toLowerCase()) {
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .set({
        'name': name.text.trim(),
        'mobile': mobile.text.trim(),
        'gender': gender,
        'dateOfBirth': Timestamp.fromDate(dob!),
        'weight': newWeight,
        'height': newHeight,
        'email': user.email,
        'imageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (newEmail.toLowerCase() !=
          (user.email ?? '').toLowerCase()) {
        message('Verification link sent to your new email.');
      } else {
        message('Profile saved successfully!');
      }
    } on FirebaseAuthException catch (e) {
      message(e.message ?? 'Unable to update email.');
    } catch (e) {
      message('Unable to save profile.');
    }

    if (mounted) setState(() => saving = false);
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context, '/', (route) => false,
    );
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Widget field(String title, TextEditingController controller,
      {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            )),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: type,
          style: const TextStyle(fontSize: 17),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    email.dispose();
    weight.dispose();
    height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: const Color(0xFFE8F5E9),
                    backgroundImage: imageFile != null
                        ? FileImage(imageFile!)
                        : imageUrl != null
                        ? NetworkImage(imageUrl!)
                    as ImageProvider
                        : null,
                    child: imageFile == null && imageUrl == null
                        ? const Icon(Icons.person,
                        size: 65,
                        color: Color(0xFF2E7D32))
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF2E7D32),
                      child: IconButton(
                        onPressed:
                        uploading ? null : showImageOptions,
                        icon: const Icon(Icons.camera_alt,
                            color: Colors.white),
                      ),
                    ),
                  ),
                  if (uploading)
                    const Positioned.fill(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            const Text('Basic Details',
                style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),

            field('Full Name', name),
            const SizedBox(height: 20),

            const Text('Date of Birth',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: selectDate,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.all(17),
              ),
              child: Text(
                dob == null
                    ? 'Select Date of Birth'
                    : '${dob!.day}/${dob!.month}/${dob!.year}',
              ),
            ),
            const SizedBox(height: 20),

            const Text('Gender',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: gender,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: ['Male', 'Female', 'Other']
                  .map((value) => DropdownMenuItem(
                value: value,
                child: Text(value),
              ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => gender = value);
                }
              },
            ),

            const SizedBox(height: 30),
            const Text('Contact Details',
                style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),

            field('Mobile Number', mobile,
                type: TextInputType.phone),
            const SizedBox(height: 20),

            field('Email Address', email,
                type: TextInputType.emailAddress),
            const SizedBox(height: 8),
            const Text(
              'A verification link will be sent when you change your email.',
              style: TextStyle(
                  color: Colors.black54, fontSize: 13),
            ),

            const SizedBox(height: 30),
            const Text('Personal Details',
                style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),

            field('Weight (kg)', weight,
                type: const TextInputType.numberWithOptions(
                    decimal: true)),
            const SizedBox(height: 20),

            field('Height (cm)', height,
                type: const TextInputType.numberWithOptions(
                    decimal: true)),

            const SizedBox(height: 30),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: saving ? null : saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: saving
                    ? const CircularProgressIndicator(
                    color: Colors.white)
                    : const Text('Save Profile',
                    style: TextStyle(fontSize: 18)),
              ),
            ),

            const SizedBox(height: 15),
            SizedBox(
              height: 55,
              child: OutlinedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout',
                    style: TextStyle(
                        color: Colors.red, fontSize: 18)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
