import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/meal_entry.dart';
import '../models/weight_entry.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class NutritionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  String? _currentUid;
  StreamSubscription<List<MealEntry>>? _mealsSub;
  StreamSubscription<List<WeightEntry>>? _weightsSub;

  List<MealEntry> _meals = [];
  List<WeightEntry> _weights = [];
  bool _isSaving = false;

  NutritionProvider({
    FirestoreService? firestoreService,
    StorageService? storageService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? StorageService();

  List<MealEntry> get allMeals => _meals;
  List<WeightEntry> get weights => _weights;
  bool get isSaving => _isSaving;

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

  double get todayProtein =>
      todayMeals.fold(0.0, (sum, item) => sum + item.protein);

  double get todayCarbs =>
      todayMeals.fold(0.0, (sum, item) => sum + item.carbs);

  double get todayFat => todayMeals.fold(0.0, (sum, item) => sum + item.fat);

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
    required double protein,
    required double carbs,
    required double fat,
    required String mealType,
    File? photoFile,
    String? existingImageUrl,
  }) async {
    if (_currentUid == null) return;
    _isSaving = true;
    notifyListeners();

    try {
      String? imageUrl = existingImageUrl;
      if (photoFile != null) {
        final fileName =
            '${_currentUid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await _storageService.uploadImage(
          file: photoFile,
          folder: 'meal_photos',
          fileName: fileName,
        );
      }

      final meal = MealEntry(
        id: '',
        name: name.trim(),
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        mealType: mealType,
        date: DateTime.now(),
        imageUrl: imageUrl,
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
