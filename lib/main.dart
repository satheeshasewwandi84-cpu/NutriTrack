import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'providers/meal_provider.dart';

// Main function: Starts the application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable Firestore offline persistence.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  // Run the application.
  runApp(const NutriTrack());
}

// Main application widget.
class NutriTrack extends StatelessWidget {
  const NutriTrack({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Provide MealProvider to the application.
      create: (context) => MealProvider(),

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NutriTrack',

        // Application theme.
        theme: ThemeData(
          primaryColor: const Color(0xFF2E7D32),
          scaffoldBackgroundColor: const Color(0xFFF1F8E9),
          useMaterial3: true,

          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
          ),
        ),

        // First screen displayed when the app starts.
        home: const LoginScreen(),
      ),
    );
  }
}
