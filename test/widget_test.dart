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
  test('FoodItem.fromJson parses valid recipe item', () {
    final json = {
      'id': 4,
      'name': 'Chicken Alfredo Pasta',
      'cuisine': 'Italian',
      'caloriesPerServing': 500,
      'mealType': ['Lunch', 'Dinner'],
      'prepTimeMinutes': 15,
    };

    final item = FoodItem.fromJson(json);

    expect(item.id, 4);
    expect(item.name, 'Chicken Alfredo Pasta');
    expect(item.cuisine, 'Italian');
    expect(item.calories, 500);
    expect(item.mealType, 'Lunch');
    expect(item.prepTimeMinutes, 15);
  });

  test('FoodApiService returns parsed items on 200 response', () async {
    final mockClient = MockClient((request) async {
      final body = jsonEncode({
        'recipes': [
          {
            'id': 1,
            'name': 'Grilled Chicken Salad',
            'cuisine': 'American',
            'caloriesPerServing': 320,
            'mealType': ['Lunch'],
            'prepTimeMinutes': 10,
          },
        ],
      });
      return http.Response(body, 200);
    });

    final service = FoodApiService(client: mockClient);
    final results = await service.searchFoods('chicken');

    expect(results.length, 1);
    expect(results.first.name, 'Grilled Chicken Salad');
    expect(results.first.calories, 320);
  });

  test('FoodApiService throws FoodApiException on server error', () async {
    final mockClient = MockClient((_) async => http.Response('Error', 500));
    final service = FoodApiService(client: mockClient);

    expect(
      () => service.searchFoods('pasta'),
      throwsA(isA<FoodApiException>()),
    );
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
      () => service.searchFoods('salad'),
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
        return http.Response(jsonEncode({'recipes': []}), 200);
      }
      return http.Response(
        jsonEncode({
          'recipes': [
            {
              'id': 2,
              'name': 'Tomato Soup',
              'cuisine': 'Mediterranean',
              'caloriesPerServing': 180,
              'mealType': ['Dinner'],
              'prepTimeMinutes': 20,
            },
          ],
        }),
        200,
      );
    });

    final provider = FoodSearchProvider(
      apiService: FoodApiService(client: mockClient),
    );

    await provider.search('soup');
    expect(provider.status, SearchStatus.empty);

    await provider.retry();
    expect(provider.status, SearchStatus.loaded);
    expect(provider.results.first.name, 'Tomato Soup');
  });

  testWidgets('CalorieProgressCard displays calories and remaining',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CalorieProgressCard(
            consumed: 1200,
            goal: 2000,
          ),
        ),
      ),
    );

    expect(find.text('1200 / 2000 kcal'), findsOneWidget);
    expect(find.text('800 kcal remaining today'), findsOneWidget);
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
