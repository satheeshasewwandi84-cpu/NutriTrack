import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/meal.dart';
import '../repositories/meal_repository.dart';

class MealProvider extends ChangeNotifier {
  // Repository connection.
  final MealRepository _repository;

  // Store meal records.
  List<Meal> _meals = [];

  // Loading and error states.
  bool _isLoading = false;
  String? _errorMessage;

  // Listen to Firestore changes.
  StreamSubscription<List<Meal>>? _mealSubscription;

  // Constructor.
  MealProvider({MealRepository? repository})
      : _repository = repository ?? MealRepository() {
    loadMeals();
  }

  // Get meal records.
  List<Meal> get meals => _meals;

  // Get loading state.
  bool get isLoading => _isLoading;

  // Get error message.
  String? get errorMessage => _errorMessage;

  // Load meals from Firestore.
  Future<void> loadMeals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _mealSubscription?.cancel();

      _mealSubscription = _repository.getMeals().listen(
            (mealList) {
          _meals = mealList;
          _isLoading = false;
          _errorMessage = null;

          notifyListeners();
        },
        onError: (error) {
          _isLoading = false;
          _errorMessage = 'Unable to load meals.';

          notifyListeners();
        },
      );
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Unable to load meals.';

      notifyListeners();
    }
  }

  // Add a new meal.
  Future<void> addMeal(Meal meal) async {
    _saveInBackground(
          () => _repository.addMeal(meal),
    );
  }

  // Update an existing meal.
  Future<void> updateMeal(Meal meal) async {
    _saveInBackground(
          () => _repository.updateMeal(meal),
    );
  }

  // Delete a meal.
  Future<void> deleteMeal(String id) async {
    _saveInBackground(
          () => _repository.deleteMeal(id),
    );
  }

  // Save data without blocking the screen.
  void _saveInBackground(
      Future<void> Function() operation,
      ) {
    operation().catchError((error) {
      _errorMessage = 'Unable to save meal data.';
      notifyListeners();
    });
  }

  // Calculate total calories.
  int get totalCalories {
    return _meals.fold(
      0,
          (total, meal) => total + meal.calories,
    );
  }

  // Calculate total protein.
  double get totalProtein {
    return _meals.fold(
      0.0,
          (total, meal) => total + meal.protein,
    );
  }

  // Calculate total carbohydrates.
  double get totalCarbs {
    return _meals.fold(
      0.0,
          (total, meal) => total + meal.carbs,
    );
  }

  // Calculate total fat.
  double get totalFat {
    return _meals.fold(
      0.0,
          (total, meal) => total + meal.fat,
    );
  }

  // Cancel the stream when the provider is removed.
  @override
  void dispose() {
    _mealSubscription?.cancel();
    super.dispose();
  }
}
