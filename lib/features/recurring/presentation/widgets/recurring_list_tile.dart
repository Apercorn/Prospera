import 'package:flutter/material.dart';

class RecurringListTile extends StatelessWidget {
  final String categoryName;
  final double amount;
  final bool isExpense;
  final String frequencyLabel;
  final String nextDateLabel;
  final bool isActive;
  final VoidCallback? onTap;

  const RecurringListTile({
    super.key,
    required this.categoryName,
    required this.amount,
    required this.isExpense,
    required this.frequencyLabel,
    required this.nextDateLabel,
    this.isActive = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        Icons.repeat,
        color: isActive ? theme.colorScheme.primary : theme.colorScheme.outline,
      ),
      title: Text(
        categoryName,
        style: TextStyle(color: isActive ? null : theme.colorScheme.outline),
      ),
      subtitle: Text('$frequencyLabel · Next: $nextDateLabel'),
      trailing: Text(
        '${isExpense ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
        style: theme.textTheme.titleSmall?.copyWith(
          color: isExpense ? theme.colorScheme.error : const Color(0xFF4CAF50),
        ),
      ),
      onTap: onTap,
    );
  }
}
