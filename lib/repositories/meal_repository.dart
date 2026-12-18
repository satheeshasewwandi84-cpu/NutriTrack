import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

class MealRepository {
  final FirebaseFirestore _firestore;

  MealRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Firestore meals collection.
  CollectionReference<Map<String, dynamic>> get _mealCollection {
    return _firestore.collection('meals');
  }

  // Get all meals.
  Stream<List<Meal>> getMeals() {
    return _mealCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((document) => Meal.fromFirestore(document))
          .toList();
    });
  }

  // Add a new meal.
  Future<void> addMeal(Meal meal) async {
    final document = _mealCollection.doc();

    await document.set(meal.toFirestore());
  }

  // Update an existing meal.
  Future<void> updateMeal(Meal meal) async {
    await _mealCollection
        .doc(meal.id)
        .update(meal.toFirestore());
  }

  // Delete a meal.
  Future<void> deleteMeal(String mealId) async {
    await _mealCollection.doc(mealId).delete();
  }

  // Get a meal by its ID.
  Future<Meal?> getMealById(String mealId) async {
    final document = await _mealCollection.doc(mealId).get();

    if (!document.exists) {
      return null;
    }

    return Meal.fromFirestore(document);
  }
}
