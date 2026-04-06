import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: EmptyState(
        icon: Icons.pie_chart_outline,
        title: 'No budgets set',
        subtitle: 'Create budgets to track spending by category',
        action: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.addBudget),
          icon: const Icon(Icons.add),
          label: const Text('Add Budget'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addBudget),
        child: const Icon(Icons.add),
      ),
    );
  }
}
