import 'package:flutter/material.dart';

class AddEditRecurringScreen extends StatelessWidget {
  final int? recurringId;

  const AddEditRecurringScreen({super.key, this.recurringId});

  bool get isEditing => recurringId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Recurring' : 'Add Recurring'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Recurring transaction form goes here')),
      ),
    );
  }
}
