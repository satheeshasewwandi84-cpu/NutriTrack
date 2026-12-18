import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'main_navigation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controllers for registration fields.
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Password visibility and loading states.
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  // Display messages to the user.
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Register a new user.
  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Check whether all fields are filled.
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage('Please fill in all fields.');
      return;
    }

    // Validate email address.
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      showMessage('Please enter a valid email address.');
      return;
    }

    // Check password length.
    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters.');
      return;
    }

    // Check whether passwords match.
    if (password != confirmPassword) {
      showMessage('Passwords do not match.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Create a new Firebase Authentication account.
      final result = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;

      if (user != null) {
        // Set the user's display name.
        await user.updateDisplayName(name);

        // Create a profile document in Firestore.
        await FirebaseFirestore.instance
            .collection('user_profiles')
            .doc(user.uid)
            .set({
          'name': name,
          'email': email,
          'mobile': '',
          'gender': 'Male',
          'weight': 0,
          'height': 0,
          'dateOfBirth': null,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        // Navigate to the main application screen.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (error) {
      // Handle Firebase registration errors.
      String errorMessage =
          'Registration failed. Please try again.';

      if (error.code == 'email-already-in-use') {
        errorMessage = 'This email is already registered.';
      } else if (error.code == 'invalid-email') {
        errorMessage = 'Please enter a valid email address.';
      } else if (error.code == 'weak-password') {
        errorMessage = 'Please choose a stronger password.';
      } else if (error.code == 'network-request-failed') {
        errorMessage = 'Please check your internet connection.';
      }

      showMessage(errorMessage);
    } catch (error) {
      showMessage('Something went wrong. Please try again.');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Release text controllers.
  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F8E9),
        title: const Text('Create Account'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 15),

            // Application logo.
            Image.asset(
              'assets/images/nutritrack_logo.png',
              width: 65,
              height: 65,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 15),

            const Text(
              'Create Your Account',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 30),

            // Name field.
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // Email field.
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // Password field.
            TextField(
              controller: passwordController,
              obscureText: hidePassword,
              decoration: InputDecoration(
                hintText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Confirm password field.
            TextField(
              controller: confirmPasswordController,
              obscureText: hideConfirmPassword,
              decoration: InputDecoration(
                hintText: 'Confirm Password',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    hideConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      hideConfirmPassword = !hideConfirmPassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Register button.
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Register',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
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
