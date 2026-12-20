import 'package:cloud_firestore/cloud_firestore.dart';

class WeightEntry {
  final String id;
  final double weightKg;
  final String note;
  final DateTime date;

  WeightEntry({
    required this.id,
    required this.weightKg,
    this.note = '',
    required this.date,
  });

  factory WeightEntry.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['date'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    return WeightEntry(
      id: id,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0.0,
      note: (map['note'] ?? '').toString(),
      date: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'note': note,
      'date': Timestamp.fromDate(date),
    };
  }
}
