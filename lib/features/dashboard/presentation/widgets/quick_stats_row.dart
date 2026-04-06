import 'package:flutter/material.dart';

class QuickStatsRow extends StatelessWidget {
  final int transactionCount;
  final int categoryCount;
  final int accountCount;

  const QuickStatsRow({
    super.key,
    this.transactionCount = 0,
    this.categoryCount = 0,
    this.accountCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _StatChip(label: 'Transactions', count: transactionCount),
          const SizedBox(width: 8),
          _StatChip(label: 'Categories', count: categoryCount),
          const SizedBox(width: 8),
          _StatChip(label: 'Accounts', count: accountCount),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;

  const _StatChip({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
