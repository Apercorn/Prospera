import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goals')),
      body: EmptyState(
        icon: Icons.savings_outlined,
        title: 'No savings goals',
        subtitle: 'Start saving towards something',
        action: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.addSavings),
          icon: const Icon(Icons.add),
          label: const Text('Add Goal'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addSavings),
        child: const Icon(Icons.add),
      ),
    );
  }
}
