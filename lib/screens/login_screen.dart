import 'package:flutter/material.dart';

import 'register_screen.dart';
import 'login_form_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background image.
            Positioned.fill(
              child: Image.asset(
                'assets/images/health_fitness_background.png',
                fit: BoxFit.cover,
              ),
            ),

            // Light background overlay.
            Positioned.fill(
              child: Container(
                color: const Color(0xFFF1F8E9)
                    .withValues(alpha: 0.25),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Application logo.
                  Container(
                    width: 140,
                    height: 140,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Image.asset(
                      'assets/images/nutritrack_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Welcome to',
                    style: TextStyle(
                      fontSize: 28,
                      color: Color(0xFF263238),
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'NutriTrack',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Eat Better. Live Healthier.',
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF263238),
                    ),
                  ),

                  const Spacer(flex: 4),

                  // Navigate to Register Screen.
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const RegisterScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Navigate to Login Form Screen.
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const LoginFormScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Already have an account? Sign In',
                      style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
