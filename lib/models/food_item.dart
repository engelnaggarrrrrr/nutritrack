class FoodItem {
  final int id;
  final String name;
  final int calories;
  final String mealType;

  FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.mealType,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['mealType'];
    String firstType = 'Lunch';
    if (rawTypes is List && rawTypes.isNotEmpty) {
      final candidate = rawTypes.first.toString();
      if (['Breakfast', 'Lunch', 'Dinner', 'Snack'].contains(candidate)) {
        firstType = candidate;
      }
    }

    return FoodItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? 'Unknown Meal').toString(),
      calories: (json['caloriesPerServing'] as num?)?.toInt() ?? 0,
      mealType: firstType,
    );
  }
}
