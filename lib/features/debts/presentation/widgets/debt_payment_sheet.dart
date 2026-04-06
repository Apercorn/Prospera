import 'package:flutter/material.dart';

class DebtPaymentSheet extends StatelessWidget {
  final String counterpartyName;

  const DebtPaymentSheet({super.key, required this.counterpartyName});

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
            'Record Payment to $counterpartyName',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          // TODO: Amount input + confirm button
          const Center(child: Text('Payment form goes here')),
        ],
      ),
    );
  }
}
