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
    final uri = cleanQuery.isEmpty
        ? Uri.https('dummyjson.com', '/recipes', {'limit': '10'})
        : Uri.https(
            'dummyjson.com',
            '/recipes/search',
            {'q': cleanQuery, 'limit': '15'},
          );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw FoodApiException(
          'Server returned error (${response.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawRecipes = (decoded['recipes'] as List<dynamic>?) ?? [];

      return rawRecipes
          .whereType<Map<String, dynamic>>()
          .map(FoodItem.fromJson)
          .toList();
    } on SocketException {
      throw FoodApiException(
        'No internet connection. Check your network and try again.',
      );
    } on TimeoutException {
      throw FoodApiException(
        'Request timed out. Please try again.',
      );
    } on FormatException {
      throw FoodApiException('Could not read the response from the server.');
    }
  }
}
