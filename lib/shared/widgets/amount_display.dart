import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AmountDisplay extends StatelessWidget {
  final double amount;
  final bool showSign;
  final TextStyle? style;

  const AmountDisplay({
    super.key,
    required this.amount,
    this.showSign = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = amount >= 0;
    final color = isPositive ? AppColors.income : AppColors.expense;
    final prefix = showSign ? (isPositive ? '+' : '') : '';
    final text = '$prefix\$${amount.abs().toStringAsFixed(2)}';

    return Text(
      text,
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: showSign ? color : null,
      ),
    );
  }
}
