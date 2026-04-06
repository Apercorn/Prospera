import 'package:flutter/material.dart';

class AddEditSavingsScreen extends StatelessWidget {
  final int? goalId;

  const AddEditSavingsScreen({super.key, this.goalId});

  bool get isEditing => goalId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Goal' : 'New Savings Goal')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Savings goal form goes here')),
      ),
    );
  }
}
