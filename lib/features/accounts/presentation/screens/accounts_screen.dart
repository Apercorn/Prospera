import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/accounts_provider.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(allAccountsProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: const Text('Accounts')),
          accountsAsync.when(
            loading:
                () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
            error:
                (e, _) => SliverFillRemaining(
                  child: Center(child: Text('Error: $e')),
                ),
            data: (accounts) {
              if (accounts.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'No accounts yet',
                    subtitle:
                        'Add your bank accounts or wallets to start tracking',
                    action: FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.addAccount),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Account'),
                    ),
                  ),
                );
              }

              // Group by type
              final checking =
                  accounts.where((a) => a.type == 'checking').toList();
              final savings =
                  accounts.where((a) => a.type == 'savings').toList();

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverList.list(
                  children: [
                    // ── Total balance ──────────────────────────────
                    _TotalBalanceCard(accounts: accounts),
                    const SizedBox(height: 20),

                    if (checking.isNotEmpty) ...[
                      _SectionLabel('Checking', cs: cs),
                      const SizedBox(height: 8),
                      ...checking.map((a) => _AccountCard(account: a)),
                      const SizedBox(height: 16),
                    ],
                    if (savings.isNotEmpty) ...[
                      _SectionLabel('Savings', cs: cs),
                      const SizedBox(height: 8),
                      ...savings.map((a) => _AccountCard(account: a)),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addAccount),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final ColorScheme cs;
  const _SectionLabel(this.label, {required this.cs});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: cs.primary,
      ),
    );
  }
}

class _TotalBalanceCard extends StatelessWidget {
  final List accounts;
  const _TotalBalanceCard({required this.accounts});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final total = accounts.fold<double>(0, (sum, a) => sum + a.balance);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primaryContainer, cs.secondaryContainer],
        ),
        borderRadius: BorderRadius.circular(20),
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
            '\$${total.toStringAsFixed(2)}',
            style: tt.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${accounts.length} account${accounts.length == 1 ? '' : 's'}',
            style: tt.bodySmall?.copyWith(
              color: cs.onPrimaryContainer.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final dynamic account;
  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = Color(account.colorValue);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            IconData(account.iconCode, fontFamily: 'MaterialIcons'),
            color: color,
            size: 22,
          ),
        ),
        title: Text(account.name, style: tt.bodyLarge),
        subtitle:
            account.description.isNotEmpty
                ? Text(
                  account.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                )
                : Text(
                  account.currencyCode,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
        trailing: Text(
          '${account.balance < 0 ? "-" : ""}\$${account.balance.abs().toStringAsFixed(2)}',
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        onTap: () => context.push(AppRoutes.accountDetail(account.id)),
      ),
    );
  }
}
