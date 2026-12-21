import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/food_search_provider.dart';
import '../widgets/error_retry_view.dart';
import 'add_meal_screen.dart';

class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final _searchController = TextEditingController();
  final List<String> _quickTags = [
    'Chicken',
    'Salad',
    'Pasta',
    'Soup',
    'Smoothie',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    _searchController.text = query;
    FocusScope.of(context).unfocus();
    context.read<FoodSearchProvider>().search(query);
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<FoodSearchProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _runSearch,
            decoration: InputDecoration(
              hintText: 'Search meals (e.g. chicken, salad, pasta)...',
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
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _quickTags.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tag = _quickTags[index];
              return ActionChip(
                label: Text(tag),
                onPressed: () => _runSearch(tag),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildBody(searchProvider)),
      ],
    );
  }

  Widget _buildBody(FoodSearchProvider provider) {
    switch (provider.status) {
      case SearchStatus.idle:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 54, color: Colors.grey[400]),
                const SizedBox(height: 10),
                Text(
                  'Search meals and calories from the live Recipes API',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );

      case SearchStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case SearchStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined, size: 52, color: Colors.grey[400]),
                const SizedBox(height: 10),
                Text(
                  'No meals found for "${provider.lastQuery}".',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );

      case SearchStatus.error:
        return ErrorRetryView(
          message: provider.errorMessage ?? 'Failed to load meal data.',
          onRetry: provider.retry,
        );

      case SearchStatus.loaded:
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: provider.results.length,
          itemBuilder: (context, index) {
            final item = provider.results[index];
            return _FoodResultTile(
              item: item,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddMealScreen(initialFood: item),
                  ),
                );
              },
            );
          },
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
        subtitle: Text(
          '${item.cuisine} • ${item.calories} kcal • ${item.prepTimeMinutes} min',
        ),
        trailing: const Icon(Icons.add_circle_outline),
      ),
    );
  }
}
