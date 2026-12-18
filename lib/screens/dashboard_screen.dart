import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/meal_provider.dart';
import '../widgets/nutrition_card.dart';
import 'add_meal_screen.dart';
import 'meal_history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final today = DateTime.now();

    // Get today's meals.
    final todayMeals = provider.meals.where((meal) {
      final date = meal.createdAt;

      return date != null &&
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
    });

    // Calculate today's nutrition values.
    double calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;

    for (final meal in todayMeals) {
      calories += meal.calories;
      protein += meal.protein;
      carbs += meal.carbs;
      fat += meal.fat;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),

      appBar: AppBar(
        title: const Text(
          'NutriTrack',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: provider.isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2E7D32),
        ),
      )
          : provider.errorMessage != null && provider.meals.isEmpty
          ? Center(
        child: Text(
          'Something went wrong.\n${provider.errorMessage}',
          textAlign: TextAlign.center,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome to NutriTrack!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Track your daily nutrition and eat healthy.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Nutrition Overview',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: NutritionCard(
                    title: 'Calories',
                    amount: '${calories.toStringAsFixed(0)} kcal',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: NutritionCard(
                    title: 'Protein',
                    amount: '${protein.toStringAsFixed(1)} g',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: NutritionCard(
                    title: 'Carbs',
                    amount: '${carbs.toStringAsFixed(1)} g',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: NutritionCard(
                    title: 'Fat',
                    amount: '${fat.toStringAsFixed(1)} g',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Open Add Meal screen.
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const AddMealScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Meal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Open Meal History screen.
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const MealHistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history),
                label: const Text('Meal History'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
