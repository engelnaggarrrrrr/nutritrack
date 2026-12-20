import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

class FoodApiException implements Exception {
  final String message;
  FoodApiException(this.message);

  @override
  String toString() => message;
}

class FoodApiService {
  final http.Client _client;

  FoodApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<FoodItem>> searchFoods(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/cgi/search.pl',
      {
        'search_terms': cleanQuery,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '20',
        'fields': 'code,product_name,brands,nutriments,image_front_small_url',
      },
    );

    try {
      final response = await _client.get(
        uri,
        headers: {'User-Agent': 'NutriTrack-Flutter-App/1.0'},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        throw FoodApiException(
          'Server returned error (${response.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawProducts = (decoded['products'] as List<dynamic>?) ?? [];

      return rawProducts
          .whereType<Map<String, dynamic>>()
          .map(FoodItem.fromJson)
          .where((item) => item.name != 'Unknown Food')
          .toList();
    } on SocketException {
      throw FoodApiException(
        'No internet connection. Check your network and try again.',
      );
    } on TimeoutException {
      throw FoodApiException(
        'Request timed out. The nutrition server took too long to respond.',
      );
    } on FormatException {
      throw FoodApiException('Could not read the response from the server.');
    }
  }
}
