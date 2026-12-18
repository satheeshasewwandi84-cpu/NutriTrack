import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/meal_provider.dart';

class AddMealScreen extends StatefulWidget {
  final String? mealId;
  final Meal? initialData;
  final VoidCallback? onBackToHome;

  const AddMealScreen({
    super.key,
    this.mealId,
    this.initialData,
    this.onBackToHome,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final nameController = TextEditingController();
  final caloriesController = TextEditingController();
  final proteinController = TextEditingController();
  final carbsController = TextEditingController();
  final fatController = TextEditingController();

  String mealType = 'Breakfast';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    // Load existing details when editing a meal.
    final meal = widget.initialData;

    if (meal != null) {
      nameController.text = meal.mealName;
      caloriesController.text = meal.calories.toString();
      proteinController.text = meal.protein.toString();
      carbsController.text = meal.carbs.toString();
      fatController.text = meal.fat.toString();
      mealType = meal.mealType;
    }
  }

  void goBack() {
    if (widget.mealId != null) {
      Navigator.pop(context);
    } else if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> saveMeal() async {
    final name = nameController.text.trim();
    final calories = int.tryParse(caloriesController.text.trim());
    final protein = double.tryParse(proteinController.text.trim());
    final carbs = double.tryParse(carbsController.text.trim());
    final fat = double.tryParse(fatController.text.trim());

    // Validate input fields.
    if (name.isEmpty ||
        calories == null ||
        protein == null ||
        carbs == null ||
        fat == null) {
      showMessage('Please enter all meal details correctly.');
      return;
    }

    // Prevent negative values.
    if (calories < 0 || protein < 0 || carbs < 0 || fat < 0) {
      showMessage('Values cannot be negative.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    final meal = Meal(
      id: widget.mealId ?? '',
      mealName: name,
      mealType: mealType,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      createdAt: widget.initialData?.createdAt ?? DateTime.now(),
    );

    try {
      final provider = context.read<MealProvider>();

      if (widget.mealId == null) {
        await provider.addMeal(meal);
      } else {
        await provider.updateMeal(meal);
      }

      if (!mounted) return;

      showMessage(
        widget.mealId == null
            ? 'Meal added successfully!'
            : 'Meal updated successfully!',
      );

      if (widget.mealId != null) {
        Navigator.pop(context);
      } else {
        nameController.clear();
        caloriesController.clear();
        proteinController.clear();
        carbsController.clear();
        fatController.clear();

        setState(() {
          mealType = 'Breakfast';
        });
      }
    } catch (error) {
      showMessage('Unable to save meal. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildField(
      String label,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF2E7D32),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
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
        title: Text(
          widget.mealId == null ? 'Add Meal' : 'Edit Meal',
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.mealId == null
                  ? 'Enter Meal Details'
                  : 'Update Meal Details',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Enter your food details and nutritional values.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Meal Name',
                hintText: 'Example: Rice and Chicken',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF2E7D32),
                    width: 2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              initialValue: mealType,
              decoration: InputDecoration(
                labelText: 'Meal Type',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF2E7D32),
                    width: 2,
                  ),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Breakfast',
                  child: Text('Breakfast'),
                ),
                DropdownMenuItem(
                  value: 'Lunch',
                  child: Text('Lunch'),
                ),
                DropdownMenuItem(
                  value: 'Dinner',
                  child: Text('Dinner'),
                ),
                DropdownMenuItem(
                  value: 'Snack',
                  child: Text('Snack'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    mealType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            buildField('Calories (kcal)', caloriesController),
            buildField('Protein (g)', proteinController),
            buildField('Carbohydrates (g)', carbsController),
            buildField('Fat (g)', fatController),

            const SizedBox(height: 10),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveMeal,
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
                    : Text(
                  widget.mealId == null
                      ? 'Save Meal'
                      : 'Update Meal',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            OutlinedButton(
              onPressed: goBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2E7D32),
                side: const BorderSide(
                  color: Color(0xFF2E7D32),
                ),
                padding: const EdgeInsets.all(15),
              ),
              child: Text(
                widget.mealId == null
                    ? 'Back to Home'
                    : 'Back to History',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
