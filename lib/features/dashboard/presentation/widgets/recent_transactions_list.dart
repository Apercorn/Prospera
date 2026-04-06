import 'package:flutter/material.dart';

class RecentTransactionsList extends StatelessWidget {
  const RecentTransactionsList({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Recent Transactions',
            style: theme.textTheme.titleMedium,
          ),
        ),
        // TODO: List of recent TransactionListTiles
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('No recent transactions')),
        ),
      ],
    );
  }
}
