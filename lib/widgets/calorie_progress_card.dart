import 'package:flutter/material.dart';

class CalorieProgressCard extends StatelessWidget {
  final int consumed;
  final int goal;
  final double protein;
  final double carbs;
  final double fat;

  const CalorieProgressCard({
    super.key,
    required this.consumed,
    required this.goal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final safeGoal = goal <= 0 ? 2000 : goal;
    final progress = (consumed / safeGoal).clamp(0.0, 1.0);
    final remaining = safeGoal - consumed;
    final isOver = remaining < 0;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Today\'s Calories',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '$consumed / $safeGoal kcal',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 12,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isOver ? Colors.redAccent : colorScheme.primary,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              isOver
                  ? '${remaining.abs()} kcal over your daily goal'
                  : '$remaining kcal remaining today',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isOver
                        ? Colors.redAccent
                        : colorScheme.onSurfaceVariant,
                  ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _MacroColumn(
                    label: 'Protein',
                    grams: protein,
                    color: Colors.teal,
                  ),
                ),
                Expanded(
                  child: _MacroColumn(
                    label: 'Carbs',
                    grams: carbs,
                    color: Colors.orange,
                  ),
                ),
                Expanded(
                  child: _MacroColumn(
                    label: 'Fat',
                    grams: fat,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroColumn extends StatelessWidget {
  final String label;
  final double grams;
  final Color color;

  const _MacroColumn({
    required this.label,
    required this.grams,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${grams.toStringAsFixed(1)} g',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
