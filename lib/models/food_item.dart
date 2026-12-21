class FoodItem {
  final int id;
  final String name;
  final String cuisine;
  final int calories;
  final String mealType;
  final int prepTimeMinutes;

  FoodItem({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.calories,
    required this.mealType,
    required this.prepTimeMinutes,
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
      cuisine: (json['cuisine'] ?? 'General').toString(),
      calories: (json['caloriesPerServing'] as num?)?.toInt() ?? 0,
      mealType: firstType,
      prepTimeMinutes: (json['prepTimeMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}
