import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring')),
      body: EmptyState(
        icon: Icons.repeat_outlined,
        title: 'No recurring transactions',
        subtitle: 'Set up automatic income or expenses',
        action: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.addRecurring),
          icon: const Icon(Icons.add),
          label: const Text('Add Recurring'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addRecurring),
        child: const Icon(Icons.add),
      ),
    );
  }
}
