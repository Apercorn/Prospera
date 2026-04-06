import 'package:flutter/material.dart';

class BudgetProgressCard extends StatelessWidget {
  final String categoryName;
  final double targetAmount;
  final double spentAmount;
  final int colorValue;

  const BudgetProgressCard({
    super.key,
    required this.categoryName,
    required this.targetAmount,
    required this.spentAmount,
    required this.colorValue,
  });

  double get progress =>
      targetAmount > 0 ? (spentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(colorValue);
    final isOver = spentAmount > targetAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(categoryName, style: theme.textTheme.titleSmall),
                Text(
                  '\$${spentAmount.toStringAsFixed(0)} / \$${targetAmount.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        isOver
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(
                isOver ? theme.colorScheme.error : color,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}
