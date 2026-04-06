import 'package:flutter/material.dart';

class DebtCard extends StatelessWidget {
  final String counterpartyName;
  final double totalAmount;
  final double remainingAmount;
  final String directionLabel;
  final DateTime? dueDate;
  final VoidCallback? onTap;

  const DebtCard({
    super.key,
    required this.counterpartyName,
    required this.totalAmount,
    required this.remainingAmount,
    required this.directionLabel,
    this.dueDate,
    this.onTap,
  });

  double get paidPercentage =>
      totalAmount > 0
          ? ((totalAmount - remainingAmount) / totalAmount).clamp(0.0, 1.0)
          : 0.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(counterpartyName, style: theme.textTheme.titleSmall),
                  Chip(label: Text(directionLabel)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '\$${remainingAmount.toStringAsFixed(2)} remaining of \$${totalAmount.toStringAsFixed(2)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: paidPercentage,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
