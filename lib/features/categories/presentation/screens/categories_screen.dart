import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/category_icon.dart';
import '../providers/categories_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(allCategoriesProvider);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (categories) {
          final expense = categories.where((c) => c.type == 'expense').toList();
          final income = categories.where((c) => c.type == 'income').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (expense.isNotEmpty) ...[
                Text(
                  'Expense Categories',
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 8),
                ...expense.map((c) => _CategoryTile(category: c)),
                const SizedBox(height: 20),
              ],
              if (income.isNotEmpty) ...[
                Text(
                  'Income Categories',
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 8),
                ...income.map((c) => _CategoryTile(category: c)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addCategory),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final dynamic category; // drift Category data class

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: CategoryIcon(
          iconCode: category.iconCode,
          colorValue: category.colorValue,
        ),
        title: Text(category.name),
        subtitle: Text(
          category.isDefault ? 'Default' : 'Custom',
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
        ),
        trailing:
            category.isDefault
                ? null
                : IconButton(
                  icon: Icon(Icons.delete_outline, color: cs.error),
                  onPressed: () {
                    // TODO: confirm before delete
                  },
                ),
      ),
    );
  }
}
