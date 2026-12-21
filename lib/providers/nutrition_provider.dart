import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/meal_entry.dart';
import '../models/weight_entry.dart';
import '../services/firestore_service.dart';

class NutritionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  String? _currentUid;
  StreamSubscription<List<MealEntry>>? _mealsSub;
  StreamSubscription<List<WeightEntry>>? _weightsSub;

  List<MealEntry> _meals = [];
  List<WeightEntry> _weights = [];
  bool _isSaving = false;

  NutritionProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  List<MealEntry> get allMeals => _meals;
  List<WeightEntry> get weights => _weights;
  bool get isSaving => _isSaving;

  List<MealEntry> get savedUniqueMeals {
    final seen = <String>{};
    final unique = <MealEntry>[];
    for (final meal in _meals) {
      final key = meal.name.trim().toLowerCase();
      if (seen.add(key)) {
        unique.add(meal);
      }
    }
    return unique;
  }

  List<MealEntry> get todayMeals {
    final now = DateTime.now();
    return _meals.where((m) {
      return m.date.year == now.year &&
          m.date.month == now.month &&
          m.date.day == now.day;
    }).toList();
  }

  int get todayCalories =>
      todayMeals.fold(0, (sum, item) => sum + item.calories);

  double? get latestWeight =>
      _weights.isEmpty ? null : _weights.first.weightKg;

  double? get weightChange {
    if (_weights.length < 2) return null;
    return _weights.first.weightKg - _weights.last.weightKg;
  }

  void bindUser(String? uid) {
    if (_currentUid == uid) return;
    _currentUid = uid;
    _mealsSub?.cancel();
    _weightsSub?.cancel();

    if (uid == null) {
      _meals = [];
      _weights = [];
      notifyListeners();
      return;
    }

    _mealsSub = _firestoreService.watchMeals(uid).listen((data) {
      _meals = data;
      notifyListeners();
    });

    _weightsSub = _firestoreService.watchWeights(uid).listen((data) {
      _weights = data;
      notifyListeners();
    });
  }

  Future<void> addMeal({
    required String name,
    required int calories,
    required String mealType,
  }) async {
    if (_currentUid == null) return;
    _isSaving = true;
    notifyListeners();

    try {
      final meal = MealEntry(
        id: '',
        name: name.trim(),
        calories: calories,
        mealType: mealType,
        date: DateTime.now(),
      );
      await _firestoreService.addMeal(_currentUid!, meal);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteMeal(String mealId) async {
    if (_currentUid == null) return;
    await _firestoreService.deleteMeal(_currentUid!, mealId);
  }

  Future<void> addWeight(double weightKg, {String note = ''}) async {
    if (_currentUid == null) return;
    final entry = WeightEntry(
      id: '',
      weightKg: weightKg,
      note: note.trim(),
      date: DateTime.now(),
    );
    await _firestoreService.addWeight(_currentUid!, entry);
  }

  Future<void> deleteWeight(String weightId) async {
    if (_currentUid == null) return;
    await _firestoreService.deleteWeight(_currentUid!, weightId);
  }

  @override
  void dispose() {
    _mealsSub?.cancel();
    _weightsSub?.cancel();
    super.dispose();
  }
}
