import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/meal.dart';
import '../repositories/meal_repository.dart';

class MealProvider extends ChangeNotifier {
  final MealRepository _repository;

  MealProvider({MealRepository? repository})
      : _repository = repository ?? MealRepository() {
    loadMeals();
  }

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  StreamSubscription<List<Meal>>? _subscription;

  List<Meal> get meals => List.unmodifiable(_meals);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load meals
  void loadMeals() {
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();

    _subscription = _repository.getMeals().listen(
          (data) {
        _meals = data;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  // Add meal
  Future<void> addMeal(Meal meal) async {
    _saveInBackground(_repository.addMeal(meal));
  }

  // Update meal
  Future<void> updateMeal(Meal meal) async {
    _saveInBackground(_repository.updateMeal(meal));
  }

  // Delete meal
  Future<void> deleteMeal(String id) async {
    _saveInBackground(_repository.deleteMeal(id));
  }

  // Save data in background
  void _saveInBackground(Future<void> operation) {
    _errorMessage = null;
    notifyListeners();

    unawaited(
      operation.catchError((error) {
        _errorMessage = error.toString();
        notifyListeners();
      }),
    );
  }

  int get totalCalories =>
      _meals.fold(0, (total, meal) => total + meal.calories);

  double get totalProtein =>
      _meals.fold(0.0, (total, meal) => total + meal.protein);

  double get totalCarbs =>
      _meals.fold(0.0, (total, meal) => total + meal.carbs);

  double get totalFat =>
      _meals.fold(0.0, (total, meal) => total + meal.fat);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
