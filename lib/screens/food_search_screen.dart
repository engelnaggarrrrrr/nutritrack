import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/food_search_provider.dart';
import '../providers/nutrition_provider.dart';
import '../widgets/error_retry_view.dart';
import 'add_meal_screen.dart';

class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<FoodSearchProvider>();
      if (provider.status == SearchStatus.idle) {
        provider.search('');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    FocusScope.of(context).unfocus();
    context.read<FoodSearchProvider>().search(query);
  }

  void _openLogMeal(FoodItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddMealScreen(initialFood: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<FoodSearchProvider>();
    final savedMeals = context.watch<NutritionProvider>().savedUniqueMeals;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _runSearch,
            decoration: InputDecoration(
              hintText: 'Search meals (e.g. chicken, salad)...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () => _runSearch(_searchController.text),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(child: _buildBody(searchProvider, savedMeals)),
      ],
    );
  }

  Widget _buildBody(
    FoodSearchProvider provider,
    List savedMeals,
  ) {
    switch (provider.status) {
      case SearchStatus.idle:
      case SearchStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case SearchStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No meals found for "${provider.lastQuery}".',
              textAlign: TextAlign.center,
            ),
          ),
        );

      case SearchStatus.error:
        return ErrorRetryView(
          message: provider.errorMessage ?? 'Failed to load meal data.',
          onRetry: provider.retry,
        );

      case SearchStatus.loaded:
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            if (savedMeals.isNotEmpty) ...[
              Text(
                'My Saved Meals',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              ...savedMeals.map((meal) {
                final item = FoodItem(
                  id: 0,
                  name: meal.name,
                  calories: meal.calories,
                  mealType: meal.mealType,
                );
                return _FoodResultTile(
                  item: item,
                  onTap: () => _openLogMeal(item),
                );
              }),
              const SizedBox(height: 14),
            ],
            Text(
              'Online Meals',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ...provider.results.map(
              (item) => _FoodResultTile(
                item: item,
                onTap: () => _openLogMeal(item),
              ),
            ),
          ],
        );
    }
  }
}

class _FoodResultTile extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;

  const _FoodResultTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.fastfood,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${item.calories} kcal'),
        trailing: const Icon(Icons.add_circle_outline),
      ),
    );
  }
}
