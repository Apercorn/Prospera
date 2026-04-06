import 'package:flutter/material.dart';

class AddEditBudgetScreen extends StatelessWidget {
  final int? budgetId;

  const AddEditBudgetScreen({super.key, this.budgetId});

  bool get isEditing => budgetId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Budget' : 'Add Budget')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Budget form goes here')),
      ),
    );
  }
}
