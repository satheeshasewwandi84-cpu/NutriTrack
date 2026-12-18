import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/meal_provider.dart';
import 'add_meal_screen.dart';

class MealHistoryScreen extends StatefulWidget {
  const MealHistoryScreen({super.key});

  @override
  State<MealHistoryScreen> createState() =>
      _MealHistoryScreenState();
}

class _MealHistoryScreenState extends State<MealHistoryScreen> {
  final searchController = TextEditingController();

  String searchDate = '';

  // Format the meal date.
  String formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    return '${date.day}/${date.month}/${date.year}';
  }

  // Delete a meal after user confirmation.
  Future<void> deleteMeal(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text(
          'Are you sure you want to delete this meal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<MealProvider>().deleteMeal(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meal deleted successfully!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete meal: $error'),
        ),
      );
    }
  }

  // Open the Add Meal screen with existing details.
  void editMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMealScreen(
          mealId: meal.id,
          initialData: meal,
        ),
      ),
    );
  }

  // Display one nutrition detail.
  Widget nutritionRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF263238),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Display one meal as a card.
  Widget mealCard(Meal meal) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meal.mealName,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),

            const SizedBox(height: 7),

            Text(
              '${meal.mealType} • ${formatDate(meal.createdAt)}',
              style: const TextStyle(color: Colors.black54),
            ),

            const Divider(),

            nutritionRow('Calories', '${meal.calories} kcal'),
            nutritionRow('Protein', '${meal.protein} g'),
            nutritionRow('Carbs', '${meal.carbs} g'),
            nutritionRow('Fat', '${meal.fat} g'),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => editMeal(meal),
                  icon: const Icon(
                    Icons.edit,
                    color: Color(0xFF2E7D32),
                  ),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),

                TextButton.icon(
                  onPressed: () => deleteMeal(meal.id),
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();

    // Search meals by date.
    final meals = provider.meals.where((meal) {
      if (searchDate.isEmpty) return true;
      if (meal.createdAt == null) return false;

      return formatDate(meal.createdAt).contains(searchDate);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),

      appBar: AppBar(
        title: const Text('Meal History'),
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
          : provider.errorMessage != null &&
          provider.meals.isEmpty
          ? Center(
        child: Text(
          'Unable to load meals.\n${provider.errorMessage}',
          textAlign: TextAlign.center,
        ),
      )
          : Column(
        children: [
          // Search field.
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              keyboardType: TextInputType.datetime,
              onChanged: (value) {
                setState(() {
                  searchDate = value.trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by date (DD/MM/YYYY)',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF2E7D32),
                ),
                suffixIcon: searchDate.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchDate = '';
                    });
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Display meal records.
          Expanded(
            child: meals.isEmpty
                ? Center(
              child: Text(
                provider.meals.isEmpty
                    ? 'No meals added yet.'
                    : 'No meals found.',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                return mealCard(meals[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
