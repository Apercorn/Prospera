import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/category_icon.dart';
import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../transactions/presentation/providers/transactions_provider.dart';
import '../../../transactions/presentation/screens/add_edit_transaction_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final monthKey = (year: now.year, month: now.month);
    final txnAsync = ref.watch(monthTransactionsProvider(monthKey));
    final accountsAsync = ref.watch(allAccountsProvider);
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    // Derive numbers from real data
    final totalBalance =
        accountsAsync.value?.fold<double>(0.0, (s, a) => s + a.balance) ?? 0.0;
    final income =
        txnAsync.value
            ?.where((t) => t.type == 'income')
            .fold<double>(0.0, (s, t) => s + t.amount) ??
        0.0;
    final expenses =
        txnAsync.value
            ?.where((t) => t.type == 'expense')
            .fold<double>(0.0, (s, t) => s + t.amount) ??
        0.0;
    final recentTxn = txnAsync.value?.take(5).toList() ?? [];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Prospera'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            sliver: SliverList.list(
              children: [
                // ── Balance hero card ──────────────────────────────────
                _BalanceHeroCard(
                  totalBalance: totalBalance,
                  income: income,
                  expenses: expenses,
                ),
                const SizedBox(height: 12),

                // ── Quick-access grid ──────────────────────────────────
                _QuickAccessGrid(
                  onBudgets: () => context.push(AppRoutes.budgets),
                  onSavings: () => context.push(AppRoutes.savings),
                  onDebts: () => context.push(AppRoutes.debts),
                  onRecurring: () => context.push(AppRoutes.recurring),
                ),
                const SizedBox(height: 20),

                // ── Categories ─────────────────────────────────────────
                const _SectionHeader(
                  title: 'Top Categories',
                  icon: Icons.category_outlined,
                ),
                const SizedBox(height: 8),
                categoriesAsync.when(
                  loading:
                      () => const SizedBox(
                        height: 80,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  error: (e, _) => Text('Error: $e'),
                  data:
                      (categories) => _CategoriesGrid(
                        categories: categories.take(8).toList(),
                      ),
                ),
                const SizedBox(height: 20),

                // ── Recent transactions ────────────────────────────────
                const _SectionHeader(
                  title: 'Recent Transactions',
                  icon: Icons.receipt_long_outlined,
                ),
                const SizedBox(height: 8),
                if (recentTxn.isEmpty)
                  const _EmptyTransactionsCard()
                else
                  _RecentTransactionsList(
                    transactions: recentTxn,
                    categories: categoriesAsync.value ?? [],
                  ),
                const SizedBox(height: 20),

                // ── Budgets summary ────────────────────────────────────
                const _SectionHeader(
                  title: 'Budgets',
                  icon: Icons.pie_chart_outline,
                ),
                const SizedBox(height: 8),
                const _BudgetPreviewCard(
                  name: 'No budgets set',
                  spent: 0,
                  limit: 0,
                ),
                const SizedBox(height: 20),

                // ── Savings goals ──────────────────────────────────────
                const _SectionHeader(
                  title: 'Savings Goals',
                  icon: Icons.savings_outlined,
                ),
                const SizedBox(height: 8),
                const _SavingsPreviewCard(
                  name: 'No savings goals yet',
                  current: 0,
                  target: 0,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddTransactionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Balance hero card
// ═══════════════════════════════════════════════════════════════════════

class _BalanceHeroCard extends StatelessWidget {
  final double totalBalance;
  final double income;
  final double expenses;

  const _BalanceHeroCard({
    required this.totalBalance,
    required this.income,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final surplus = income - expenses;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primaryContainer, cs.secondaryContainer],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: tt.labelLarge?.copyWith(
              color: cs.onPrimaryContainer.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.format(totalBalance),
            style: tt.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _MiniStat(
                icon: Icons.arrow_downward_rounded,
                label: 'Income',
                value: CurrencyFormatter.format(income),
                color: AppColors.income,
              ),
              const SizedBox(width: 24),
              _MiniStat(
                icon: Icons.arrow_upward_rounded,
                label: 'Expenses',
                value: CurrencyFormatter.format(expenses),
                color: AppColors.expense,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (surplus >= 0 ? AppColors.income : AppColors.expense)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  CurrencyFormatter.formatSigned(surplus),
                  style: tt.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: surplus >= 0 ? AppColors.income : AppColors.expense,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: tt.labelSmall?.copyWith(
                color: cs.onPrimaryContainer.withValues(alpha: 0.6),
              ),
            ),
            Text(
              value,
              style: tt.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Quick‑access grid (2×2)
// ═══════════════════════════════════════════════════════════════════════

class _QuickAccessGrid extends StatelessWidget {
  final VoidCallback onBudgets;
  final VoidCallback onSavings;
  final VoidCallback onDebts;
  final VoidCallback onRecurring;

  const _QuickAccessGrid({
    required this.onBudgets,
    required this.onSavings,
    required this.onDebts,
    required this.onRecurring,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1,
      children: [
        _QuickAccessTile(
          icon: Icons.pie_chart_outline,
          label: 'Budgets',
          onTap: onBudgets,
        ),
        _QuickAccessTile(
          icon: Icons.savings_outlined,
          label: 'Savings',
          onTap: onSavings,
        ),
        _QuickAccessTile(
          icon: Icons.handshake_outlined,
          label: 'Debts',
          onTap: onDebts,
        ),
        _QuickAccessTile(
          icon: Icons.repeat_outlined,
          label: 'Recurring',
          onTap: onRecurring,
        ),
      ],
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAccessTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: cs.primary, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: cs.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Section header
// ═══════════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.primary,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Budget preview card
// ═══════════════════════════════════════════════════════════════════════

class _BudgetPreviewCard extends StatelessWidget {
  final String name;
  final double spent;
  final double limit;

  const _BudgetPreviewCard({
    required this.name,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );
    final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child:
          limit > 0
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(name, style: tt.bodyLarge),
                      Text(
                        '${CurrencyFormatter.format(spent)} / ${CurrencyFormatter.format(limit)}',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: cs.surfaceContainerHighest,
                      color: progress > 0.9 ? AppColors.expense : cs.primary,
                    ),
                  ),
                ],
              )
              : Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    name,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Savings preview card
// ═══════════════════════════════════════════════════════════════════════

class _SavingsPreviewCard extends StatelessWidget {
  final String name;
  final double current;
  final double target;

  const _SavingsPreviewCard({
    required this.name,
    required this.current,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child:
          target > 0
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(name, style: tt.bodyLarge),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: tt.labelLarge?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${CurrencyFormatter.format(current)} of ${CurrencyFormatter.format(target)}',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: cs.surfaceContainerHighest,
                    ),
                  ),
                ],
              )
              : Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    name,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Categories grid (from DB)
// ═══════════════════════════════════════════════════════════════════════

class _CategoriesGrid extends StatelessWidget {
  final List<Category> categories;

  const _CategoriesGrid({required this.categories});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );

    if (categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'No categories yet',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 0.85,
        children: [
          for (final cat in categories)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CategoryIcon(
                  iconCode: cat.iconCode,
                  colorValue: cat.colorValue,
                  size: 44,
                ),
                const SizedBox(height: 6),
                Text(
                  cat.name,
                  style: Theme.of(context).textTheme.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Recent transactions list (real data)
// ═══════════════════════════════════════════════════════════════════════

class _RecentTransactionsList extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;

  const _RecentTransactionsList({
    required this.transactions,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );
    final catMap = {for (final c in categories) c.id: c};

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < transactions.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 72,
                color: cs.outlineVariant.withValues(alpha: 0.3),
              ),
            _RecentTxnTile(
              transaction: transactions[i],
              category:
                  transactions[i].categoryId != null
                      ? catMap[transactions[i].categoryId]
                      : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentTxnTile extends StatelessWidget {
  final Transaction transaction;
  final Category? category;

  const _RecentTxnTile({required this.transaction, this.category});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isExpense = transaction.type == 'expense';

    return ListTile(
      dense: true,
      leading:
          category != null
              ? CategoryIcon(
                iconCode: category!.iconCode,
                colorValue: category!.colorValue,
                size: 36,
              )
              : Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_outlined,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
              ),
      title: Text(
        transaction.name.isNotEmpty
            ? transaction.name
            : category?.name ?? 'Uncategorized',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tt.bodyMedium,
      ),
      trailing: Text(
        '${isExpense ? '-' : '+'}${CurrencyFormatter.format(transaction.amount)}',
        style: tt.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: isExpense ? AppColors.expense : AppColors.income,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Empty transactions placeholder
// ═══════════════════════════════════════════════════════════════════════

class _EmptyTransactionsCard extends StatelessWidget {
  const _EmptyTransactionsCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark
            ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), cs.surface)
            : Color.alphaBlend(
              Colors.black.withValues(alpha: 0.04),
              cs.surface,
            );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: cs.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 8),
            Text(
              'No transactions this month',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
