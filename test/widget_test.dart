import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nutritrack/models/food_item.dart';
import 'package:nutritrack/providers/food_search_provider.dart';
import 'package:nutritrack/services/food_api_service.dart';
import 'package:nutritrack/widgets/calorie_progress_card.dart';
import 'package:nutritrack/widgets/error_retry_view.dart';

void main() {
  test('FoodItem.fromJson parses valid Open Food Facts product', () {
    final json = {
      'code': '123456',
      'product_name': 'Rolled Oats',
      'brands': 'Quaker',
      'nutriments': {
        'energy-kcal_100g': 389,
        'proteins_100g': 16.9,
        'carbohydrates_100g': 66.3,
        'fat_100g': 6.9,
      },
      'image_front_small_url': 'https://example.com/oats.jpg',
    };

    final item = FoodItem.fromJson(json);

    expect(item.name, 'Rolled Oats');
    expect(item.brand, 'Quaker');
    expect(item.caloriesPer100g, 389);
    expect(item.proteinPer100g, 16.9);
    expect(item.carbsPer100g, 66.3);
    expect(item.fatPer100g, 6.9);
  });

  test('FoodApiService returns parsed items on 200 response', () async {
    final mockClient = MockClient((request) async {
      final body = jsonEncode({
        'products': [
          {
            'code': '111',
            'product_name': 'Banana',
            'brands': 'Fresh',
            'nutriments': {
              'energy-kcal_100g': 89,
              'proteins_100g': 1.1,
              'carbohydrates_100g': 22.8,
              'fat_100g': 0.3,
            },
          },
        ],
      });
      return http.Response(body, 200);
    });

    final service = FoodApiService(client: mockClient);
    final results = await service.searchFoods('banana');

    expect(results.length, 1);
    expect(results.first.name, 'Banana');
    expect(results.first.caloriesPer100g, 89);
  });

  test('FoodApiService throws FoodApiException on server error', () async {
    final mockClient = MockClient((_) async => http.Response('Error', 500));
    final service = FoodApiService(client: mockClient);

    expect(
      () => service.searchFoods('oats'),
      throwsA(isA<FoodApiException>()),
    );
  });

  testWidgets('CalorieProgressCard displays calories and macros',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CalorieProgressCard(
            consumed: 1200,
            goal: 2000,
            protein: 85.5,
            carbs: 140.0,
            fat: 35.2,
          ),
        ),
      ),
    );

    expect(find.text('1200 / 2000 kcal'), findsOneWidget);
    expect(find.text('800 kcal remaining today'), findsOneWidget);
    expect(find.text('85.5 g'), findsOneWidget);
  });

  test('FoodApiService handles offline SocketException gracefully', () async {
    final mockClient = MockClient(
      (_) async => throw const SocketException('No network'),
    );
    final service = FoodApiService(client: mockClient);

    expect(
      () => service.searchFoods('chicken'),
      throwsA(
        predicate<FoodApiException>(
          (e) => e.message.contains('No internet connection'),
        ),
      ),
    );
  });

  test('FoodApiService handles TimeoutException gracefully', () async {
    final mockClient = MockClient(
      (_) async => throw TimeoutException('Timed out'),
    );
    final service = FoodApiService(client: mockClient);

    expect(
      () => service.searchFoods('apple'),
      throwsA(
        predicate<FoodApiException>(
          (e) => e.message.contains('timed out'),
        ),
      ),
    );
  });

  test('FoodSearchProvider transitions to empty and supports retry', () async {
    int attempts = 0;
    final mockClient = MockClient((_) async {
      attempts++;
      if (attempts == 1) {
        return http.Response(jsonEncode({'products': []}), 200);
      }
      return http.Response(
        jsonEncode({
          'products': [
            {
              'code': '999',
              'product_name': 'Greek Yogurt',
              'brands': 'Test',
              'nutriments': {'energy-kcal_100g': 59},
            },
          ],
        }),
        200,
      );
    });

    final provider = FoodSearchProvider(
      apiService: FoodApiService(client: mockClient),
    );

    await provider.search('yogurt');
    expect(provider.status, SearchStatus.empty);

    await provider.retry();
    expect(provider.status, SearchStatus.loaded);
    expect(provider.results.first.name, 'Greek Yogurt');
  });

  testWidgets('ErrorRetryView invokes callback when Retry is tapped',
      (tester) async {
    bool retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetryView(
            message: 'No internet connection.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('No internet connection.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
