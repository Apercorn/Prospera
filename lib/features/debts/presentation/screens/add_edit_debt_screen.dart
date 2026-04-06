import 'package:flutter/material.dart';

class AddEditDebtScreen extends StatelessWidget {
  final int? debtId;

  const AddEditDebtScreen({super.key, this.debtId});

  bool get isEditing => debtId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Debt' : 'Add Debt')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Debt form goes here')),
      ),
    );
  }
}
