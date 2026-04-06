import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SpendingDeficitCard extends StatelessWidget {
  final double income;
  final double expenses;

  const SpendingDeficitCard({
    super.key,
    required this.income,
    required this.expenses,
  });

  double get deficit => income - expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = deficit >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _StatColumn(
                label: 'Income',
                amount: income,
                color: AppColors.income,
              ),
            ),
            Expanded(
              child: _StatColumn(
                label: 'Expenses',
                amount: expenses,
                color: AppColors.expense,
              ),
            ),
            Expanded(
              child: _StatColumn(
                label: isPositive ? 'Surplus' : 'Deficit',
                amount: deficit.abs(),
                color: isPositive ? AppColors.income : theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
