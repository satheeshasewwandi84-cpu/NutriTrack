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
  // Text controllers for user details.
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();

  // Profile information.
  String gender = 'Male';
  String? imageUrl;
  File? imageFile;
  DateTime? dob;

  // Loading states.
  bool loading = true;
  bool saving = false;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Load profile details from Firestore.
  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
      return;
    }

    try {
      await user.reload();

      emailController.text =
          FirebaseAuth.instance.currentUser?.email ?? '';

      final document = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .get();

      if (document.exists) {
        final data = document.data()!;

        nameController.text = data['name'] ?? '';
        mobileController.text = data['mobile'] ?? '';
        weightController.text =
            data['weight']?.toString() ?? '';
        heightController.text =
            data['height']?.toString() ?? '';

        gender = data['gender'] ?? 'Male';
        imageUrl = data['imageUrl'];

        if (data['dateOfBirth'] != null) {
          dob = (data['dateOfBirth'] as Timestamp).toDate();
        }
      }
    } catch (error) {
      message('Unable to load profile.');
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  // Select an image from camera or gallery.
  Future<void> selectImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );

      if (picked != null && mounted) {
        setState(() {
          imageFile = File(picked.path);
        });

        await uploadImage();
      }
    } catch (error) {
      message('Unable to select image.');
    }
  }

  // Display camera and gallery options.
  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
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
        );
      },
    );
  }

  // Upload profile picture to Firebase Storage.
  Future<void> uploadImage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || imageFile == null || !mounted) {
      return;
    }

    setState(() {
      uploading = true;
    });

    try {
      final reference = FirebaseStorage.instance
          .ref()
          .child('profile_images/${user.uid}.jpg');

      await reference.putFile(imageFile!);

      imageUrl = await reference.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .set({
        'imageUrl': imageUrl,
      }, SetOptions(merge: true));

      if (mounted) {
        message('Profile picture updated!');
      }
    } catch (error) {
      if (mounted) {
        message('Unable to upload image. Check Firebase Storage.');
      }
    }

    if (mounted) {
      setState(() {
        uploading = false;
      });
    }
  }

  // Select date of birth.
  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() {
        dob = date;
      });
    }
  }

  // Save profile details.
  Future<void> saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      message('Please login first.');
      return;
    }

    // Check required fields.
    if (nameController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        weightController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty ||
        dob == null) {
      message('Please fill in all fields.');
      return;
    }

    // Convert weight and height into numbers.
    final newWeight =
    double.tryParse(weightController.text.trim());

    final newHeight =
    double.tryParse(heightController.text.trim());

    final newEmail = emailController.text.trim();

    // Validate weight and height.
    if (newWeight == null ||
        newHeight == null ||
        newWeight <= 0 ||
        newHeight <= 0) {
      message('Enter valid weight and height.');
      return;
    }

    // Validate email address.
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(newEmail)) {
      message('Enter a valid email address.');
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      // Send email verification if the email has changed.
      if (newEmail.toLowerCase() !=
          (user.email ?? '').toLowerCase()) {
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      // Save profile information in Firestore.
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .set({
        'name': nameController.text.trim(),
        'mobile': mobileController.text.trim(),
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
    } on FirebaseAuthException catch (error) {
      message(error.message ?? 'Unable to update email.');
    } catch (error) {
      message('Unable to save profile.');
    }

    if (mounted) {
      setState(() {
        saving = false;
      });
    }
  }

  // Logout from the application.
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
          (route) => false,
    );
  }

  // Show a message using SnackBar.
  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
      ),
    );
  }

  // Reusable text field.
  Widget field(
      String title,
      TextEditingController controller, {
        TextInputType type = TextInputType.text,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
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

  // Release text controllers.
  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    weightController.dispose();
    heightController.dispose();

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
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile picture.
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
                        ? const Icon(
                      Icons.person,
                      size: 65,
                      color: Color(0xFF2E7D32),
                    )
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
                        icon: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                        ),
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

            const Text(
              'Basic Details',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            field('Full Name', nameController),

            const SizedBox(height: 20),

            const Text(
              'Date of Birth',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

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

            const Text(
              'Gender',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: gender,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: ['Male', 'Female', 'Other']
                  .map(
                    (value) => DropdownMenuItem(
                  value: value,
                  child: Text(value),
                ),
              )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    gender = value;
                  });
                }
              },
            ),

            const SizedBox(height: 30),

            const Text(
              'Contact Details',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            field(
              'Mobile Number',
              mobileController,
              type: TextInputType.phone,
            ),

            const SizedBox(height: 20),

            field(
              'Email Address',
              emailController,
              type: TextInputType.emailAddress,
            ),

            const SizedBox(height: 8),

            const Text(
              'A verification link will be sent when you change your email.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Personal Details',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            field(
              'Weight (kg)',
              weightController,
              type: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            const SizedBox(height: 20),

            field(
              'Height (cm)',
              heightController,
              type: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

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
                  color: Colors.white,
                )
                    : const Text(
                  'Save Profile',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 55,
              child: OutlinedButton.icon(
                onPressed: logout,
                icon: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(
                    color: Colors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
