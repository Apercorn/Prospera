import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debts')),
      body: EmptyState(
        icon: Icons.handshake_outlined,
        title: 'No debts tracked',
        subtitle: 'Keep track of money you owe or are owed',
        action: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.addDebt),
          icon: const Icon(Icons.add),
          label: const Text('Add Debt'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addDebt),
        child: const Icon(Icons.add),
      ),
    );
  }
}
