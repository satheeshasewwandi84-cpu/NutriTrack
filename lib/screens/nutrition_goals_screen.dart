import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NutritionGoalsScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const NutritionGoalsScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<NutritionGoalsScreen> createState() =>
      _NutritionGoalsScreenState();
}

class _NutritionGoalsScreenState
    extends State<NutritionGoalsScreen> {
  final caloriesController = TextEditingController();
  final proteinController = TextEditingController();
  final carbsController = TextEditingController();
  final fatController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // Load saved nutrition goals.
  Future<void> loadGoals() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    try {
      final document = await FirebaseFirestore.instance
          .collection('nutrition_goals')
          .doc(user.uid)
          .get();

      if (document.exists) {
        final data = document.data()!;

        caloriesController.text =
            data['calories']?.toString() ?? '';
        proteinController.text =
            data['protein']?.toString() ?? '';
        carbsController.text =
            data['carbs']?.toString() ?? '';
        fatController.text =
            data['fat']?.toString() ?? '';
      } else {
        caloriesController.text = '20';
        proteinController.text = '30';
        carbsController.text = '40';
        fatController.text = '30';
      }
    } catch (error) {
      showMessage('Unable to load goals.');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Save nutrition goals to Firestore.
  Future<void> saveGoals() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    final calories =
    double.tryParse(caloriesController.text.trim());
    final protein =
    double.tryParse(proteinController.text.trim());
    final carbs =
    double.tryParse(carbsController.text.trim());
    final fat =
    double.tryParse(fatController.text.trim());

    // Check entered values.
    if (calories == null ||
        protein == null ||
        carbs == null ||
        fat == null) {
      showMessage('Please enter valid numbers.');
      return;
    }

    // Prevent invalid goal values.
    if (calories <= 0 ||
        protein < 0 ||
        carbs < 0 ||
        fat < 0) {
      showMessage('Please enter valid goal values.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('nutrition_goals')
          .doc(user.uid)
          .set({
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      showMessage('Nutrition goals saved successfully!');
    } catch (error) {
      showMessage('Unable to save nutrition goals.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Display a message to the user.
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 17),
        ),
      ),
    );
  }

  // Return to the home screen.
  void goBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  // Create a reusable goal input field.
  Widget buildGoalField({
    required String label,
    required String unit,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: Color(0xFF263238),
      ),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        labelStyle: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: Color(0xFF37474F),
        ),
        suffixStyle: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: Color(0xFF37474F),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 23,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFB0BEC5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFB0BEC5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF2E7D32),
            width: 2,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
    fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Nutrition Goals',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2E7D32),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Set Your Daily Goals',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Set your daily nutrition targets to '
                  'keep track of your food intake.',
              style: TextStyle(
                fontSize: 18,
                height: 1.6,
                color: Color(0xFF546E7A),
              ),
            ),

            const SizedBox(height: 28),

            buildGoalField(
              label: 'Daily Calories',
              unit: 'kcal',
              controller: caloriesController,
            ),

            const SizedBox(height: 24),

            buildGoalField(
              label: 'Daily Protein Goal',
              unit: 'g',
              controller: proteinController,
            ),

            const SizedBox(height: 24),

            buildGoalField(
              label: 'Daily Carbohydrate Goal',
              unit: 'g',
              controller: carbsController,
            ),

            const SizedBox(height: 24),

            buildGoalField(
              label: 'Daily Fat Goal',
              unit: 'g',
              controller: fatController,
            ),

            const SizedBox(height: 32),

            SizedBox(
              height: 60,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveGoals,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Save Goals',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: goBack,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E7D32),
                  side: const BorderSide(
                    color: Color(0xFF2E7D32),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
