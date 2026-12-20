class FoodItem {
  final String code;
  final String name;
  final String brand;
  final int caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final String? imageUrl;

  FoodItem({
    required this.code,
    required this.name,
    required this.brand,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.imageUrl,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final nutriments =
        (json['nutriments'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final rawName = (json['product_name'] ?? '').toString().trim();
    final rawBrand = (json['brands'] ?? '').toString().trim();

    return FoodItem(
      code: (json['code'] ?? '').toString(),
      name: rawName.isEmpty ? 'Unknown Food' : rawName,
      brand: rawBrand.isEmpty ? 'Generic' : rawBrand,
      caloriesPer100g: _parseDouble(nutriments['energy-kcal_100g']).round(),
      proteinPer100g: _parseDouble(nutriments['proteins_100g']),
      carbsPer100g: _parseDouble(nutriments['carbohydrates_100g']),
      fatPer100g: _parseDouble(nutriments['fat_100g']),
      imageUrl: json['image_front_small_url'] as String?,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
