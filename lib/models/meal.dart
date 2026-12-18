import 'package:cloud_firestore/cloud_firestore.dart';

class Meal {
  final String id;
  final String mealName;
  final String mealType;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final DateTime? createdAt;

  const Meal({
    required this.id,
    required this.mealName,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.createdAt,
  });

  // Convert a Firestore document into a Meal object.
  factory Meal.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data() ?? {};

    return Meal(
      id: document.id,
      mealName: data['mealName']?.toString() ?? '',
      mealType: data['mealType']?.toString() ?? 'Breakfast',
      calories: (data['calories'] as num?)?.toInt() ?? 0,
      protein: (data['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (data['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (data['fat'] as num?)?.toDouble() ?? 0.0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // Convert a Meal object into Firestore data.
  Map<String, dynamic> toFirestore() {
    return {
      'mealName': mealName,
      'mealType': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}
