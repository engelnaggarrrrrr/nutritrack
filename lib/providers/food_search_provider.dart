import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../services/food_api_service.dart';

enum SearchStatus { idle, loading, loaded, empty, error }

class FoodSearchProvider extends ChangeNotifier {
  final FoodApiService _apiService;

  SearchStatus _status = SearchStatus.idle;
  List<FoodItem> _results = [];
  String _lastQuery = '';
  String? _errorMessage;

  FoodSearchProvider({FoodApiService? apiService})
      : _apiService = apiService ?? FoodApiService();

  SearchStatus get status => _status;
  List<FoodItem> get results => _results;
  String get lastQuery => _lastQuery;
  String? get errorMessage => _errorMessage;

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _status = SearchStatus.idle;
      _results = [];
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _lastQuery = trimmed;
    _status = SearchStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await _apiService.searchFoods(trimmed);
      _results = items;
      _status = items.isEmpty ? SearchStatus.empty : SearchStatus.loaded;
    } on FoodApiException catch (e) {
      _results = [];
      _errorMessage = e.message;
      _status = SearchStatus.error;
    } catch (_) {
      _results = [];
      _errorMessage = 'Something went wrong while fetching nutrition data.';
      _status = SearchStatus.error;
    }
    notifyListeners();
  }

  Future<void> retry() => search(_lastQuery);
}
