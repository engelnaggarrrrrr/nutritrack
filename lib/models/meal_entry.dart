import 'package:cloud_firestore/cloud_firestore.dart';

class MealEntry {
  final String id;
  final String name;
  final int calories;
  final String mealType;
  final DateTime date;

  MealEntry({
    required this.id,
    required this.name,
    required this.calories,
    required this.mealType,
    required this.date,
  });

  factory MealEntry.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['date'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    return MealEntry(
      id: id,
      name: (map['name'] ?? '').toString(),
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      mealType: (map['mealType'] ?? 'Snack').toString(),
      date: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'calories': calories,
      'mealType': mealType,
      'date': Timestamp.fromDate(date),
    };
  }
}
