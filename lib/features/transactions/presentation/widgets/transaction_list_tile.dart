import 'package:flutter/material.dart';
import '../../../../shared/widgets/category_icon.dart';

class TransactionListTile extends StatelessWidget {
  final String categoryName;
  final int categoryIconCode;
  final int categoryColorValue;
  final double amount;
  final bool isExpense;
  final String note;
  final String dateLabel;
  final VoidCallback? onTap;

  const TransactionListTile({
    super.key,
    required this.categoryName,
    required this.categoryIconCode,
    required this.categoryColorValue,
    required this.amount,
    required this.isExpense,
    this.note = '',
    required this.dateLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CategoryIcon(
        iconCode: categoryIconCode,
        colorValue: categoryColorValue,
      ),
      title: Text(categoryName),
      subtitle: note.isNotEmpty ? Text(note, maxLines: 1) : null,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${isExpense ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
            style: theme.textTheme.titleSmall?.copyWith(
              color:
                  isExpense ? theme.colorScheme.error : const Color(0xFF4CAF50),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            dateLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
