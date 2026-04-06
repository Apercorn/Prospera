import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/category_icon.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../providers/transactions_provider.dart';
import 'add_edit_transaction_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  late DateTime _selectedMonth;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    if (!_isCurrentMonth) {
      setState(() {
        _selectedMonth = DateTime(
          _selectedMonth.year,
          _selectedMonth.month + 1,
        );
      });
    }
  }

  String get _monthLabel =>
      '${_monthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}';

  @override
  Widget build(BuildContext context) {
    final key = (year: _selectedMonth.year, month: _selectedMonth.month);
    final txnAsync = ref.watch(monthTransactionsProvider(key));
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity == null) return;
          if (details.primaryVelocity! > 300) {
            _goToPreviousMonth();
          } else if (details.primaryVelocity! < -300) {
            _goToNextMonth();
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Transactions'),
              bottom: _MonthSelectorBar(
                label: _monthLabel,
                onPrevious: _goToPreviousMonth,
                onNext: _isCurrentMonth ? null : _goToNextMonth,
              ),
            ),
            // ── Summary bar ──
            txnAsync.when(
              loading:
                  () => const SliverToBoxAdapter(
                    child: LinearProgressIndicator(),
                  ),
              error:
                  (e, _) => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e'),
                    ),
                  ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions yet',
                      subtitle: 'Tap + to add your first transaction',
                      action: FilledButton.icon(
                        onPressed: () => showAddTransactionSheet(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Transaction'),
                      ),
                    ),
                  );
                }

                final income = transactions
                    .where((t) => t.type == 'income')
                    .fold<double>(0, (s, t) => s + t.amount);
                final expense = transactions
                    .where((t) => t.type == 'expense')
                    .fold<double>(0, (s, t) => s + t.amount);

                // Build a category lookup map
                final Map<int, Category> categoryMap = {};
                categoriesAsync.whenData((cats) {
                  for (final c in cats) {
                    categoryMap[c.id] = c;
                  }
                });

                // Group transactions by date
                final grouped = <String, List<Transaction>>{};
                for (final t in transactions) {
                  final key =
                      '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}';
                  grouped.putIfAbsent(key, () => []).add(t);
                }

                return SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Month summary ──
                    _MonthSummary(income: income, expense: expense),
                    // ── Grouped transactions ──
                    ...grouped.entries.map((entry) {
                      final date = DateTime.parse(entry.key);
                      return _DayGroup(
                        date: date,
                        transactions: entry.value,
                        categoryMap: categoryMap,
                        onDelete:
                            (id) => ref.read(deleteTransactionProvider)(id),
                      );
                    }),
                    const SizedBox(height: 80),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddTransactionSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Month selector bar (PreferredSizeWidget for SliverAppBar.bottom)
// ═══════════════════════════════════════════════════════════════════════

class _MonthSelectorBar extends StatelessWidget implements PreferredSizeWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  const _MonthSelectorBar({
    required this.label,
    required this.onPrevious,
    this.onNext,
  });

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: onPrevious,
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.chevron_right,
                color:
                    onNext != null ? null : cs.onSurface.withValues(alpha: 0.2),
              ),
              onPressed: onNext,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Month summary bar
// ═══════════════════════════════════════════════════════════════════════

class _MonthSummary extends StatelessWidget {
  final double income;
  final double expense;

  const _MonthSummary({required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final net = income - expense;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          _SumChip(
            icon: Icons.arrow_downward_rounded,
            label: CurrencyFormatter.format(income),
            color: AppColors.income,
          ),
          const SizedBox(width: 8),
          _SumChip(
            icon: Icons.arrow_upward_rounded,
            label: CurrencyFormatter.format(expense),
            color: AppColors.expense,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (net >= 0 ? AppColors.income : AppColors.expense)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              CurrencyFormatter.formatSigned(net),
              style: tt.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: net >= 0 ? AppColors.income : AppColors.expense,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SumChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SumChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Day group
// ═══════════════════════════════════════════════════════════════════════

class _DayGroup extends StatelessWidget {
  final DateTime date;
  final List<Transaction> transactions;
  final Map<int, Category> categoryMap;
  final void Function(int id) onDelete;

  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _monthAbbr = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  const _DayGroup({
    required this.date,
    required this.transactions,
    required this.categoryMap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final dayTotal = transactions.fold<double>(
      0,
      (s, t) => t.type == 'expense' ? s - t.amount : s + t.amount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Text(
                '${_dayNames[date.weekday - 1]}, ${_monthAbbr[date.month - 1]} ${date.day}',
                style: tt.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                CurrencyFormatter.formatSigned(dayTotal),
                style: tt.labelMedium?.copyWith(
                  color: dayTotal >= 0 ? AppColors.income : AppColors.expense,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ...transactions.map(
          (t) => _TransactionTile(
            transaction: t,
            category: t.categoryId != null ? categoryMap[t.categoryId] : null,
            onDismissed: () => onDelete(t.id),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Transaction tile
// ═══════════════════════════════════════════════════════════════════════

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final Category? category;
  final VoidCallback onDismissed;

  const _TransactionTile({
    required this.transaction,
    this.category,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isExpense = transaction.type == 'expense';

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: cs.error,
        child: Icon(Icons.delete_outline, color: cs.onError),
      ),
      onDismissed: (_) => onDismissed(),
      child: ListTile(
        leading:
            category != null
                ? CategoryIcon(
                  iconCode: category!.iconCode,
                  colorValue: category!.colorValue,
                )
                : Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.receipt_outlined,
                    color: cs.onSurfaceVariant,
                    size: 22,
                  ),
                ),
        title: Text(
          transaction.name.isNotEmpty
              ? transaction.name
              : category?.name ?? 'Uncategorized',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle:
            transaction.note.isNotEmpty
                ? Text(
                  transaction.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                )
                : null,
        trailing: Text(
          '${isExpense ? '-' : '+'}${CurrencyFormatter.format(transaction.amount)}',
          style: tt.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isExpense ? AppColors.expense : AppColors.income,
          ),
        ),
      ),
    );
  }
}
