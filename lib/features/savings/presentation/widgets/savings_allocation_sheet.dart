import 'package:flutter/material.dart';

class SavingsAllocationSheet extends StatelessWidget {
  final String goalName;

  const SavingsAllocationSheet({super.key, required this.goalName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Allocate to $goalName',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          // TODO: Amount input + confirm button
          const Center(child: Text('Allocation form goes here')),
        ],
      ),
    );
  }
}
