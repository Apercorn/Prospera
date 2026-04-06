import 'package:flutter/material.dart';

class TransactionFilterBar extends StatelessWidget {
  final String? selectedType; // null = all, 'income', 'expense'
  final ValueChanged<String?> onTypeChanged;

  const TransactionFilterBar({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<String?>(
        segments: const [
          ButtonSegment(value: null, label: Text('All')),
          ButtonSegment(value: 'income', label: Text('Income')),
          ButtonSegment(value: 'expense', label: Text('Expense')),
        ],
        selected: {selectedType},
        onSelectionChanged: (set) => onTypeChanged(set.first),
      ),
    );
  }
}
