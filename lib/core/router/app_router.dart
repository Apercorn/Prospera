import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/app_scaffold.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/transactions/presentation/screens/transactions_screen.dart';
import '../../features/transactions/presentation/screens/add_edit_transaction_screen.dart';
import '../../features/transactions/presentation/screens/transaction_detail_screen.dart';
import '../../features/accounts/presentation/screens/accounts_screen.dart';
import '../../features/accounts/presentation/screens/add_edit_account_screen.dart';
import '../../features/accounts/presentation/screens/account_detail_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/budgets/presentation/screens/budgets_screen.dart';
import '../../features/budgets/presentation/screens/add_edit_budget_screen.dart';
import '../../features/savings/presentation/screens/savings_screen.dart';
import '../../features/savings/presentation/screens/add_edit_savings_screen.dart';
import '../../features/debts/presentation/screens/debts_screen.dart';
import '../../features/debts/presentation/screens/add_edit_debt_screen.dart';
import '../../features/recurring/presentation/screens/recurring_screen.dart';
import '../../features/recurring/presentation/screens/add_edit_recurring_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/categories/presentation/screens/add_edit_category_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.dashboard,
  routes: [
    // Auth
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupScreen(),
    ),

    // Main shell with bottom nav
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => AppScaffold(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: DashboardScreen()),
        ),
        GoRoute(
          path: AppRoutes.transactions,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: TransactionsScreen()),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const AddEditTransactionScreen(),
            ),
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder:
                  (context, state) => TransactionDetailScreen(
                    transactionId: int.parse(state.pathParameters['id']!),
                  ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.accounts,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: AccountsScreen()),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const AddEditAccountScreen(),
            ),
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder:
                  (context, state) => AccountDetailScreen(
                    accountId: int.parse(state.pathParameters['id']!),
                  ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.reports,
          pageBuilder:
              (context, state) =>
                  const NoTransitionPage(child: ReportsScreen()),
        ),
      ],
    ),

    // Pushed over shell
    GoRoute(
      path: AppRoutes.budgets,
      builder: (context, state) => const BudgetsScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddEditBudgetScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.savings,
      builder: (context, state) => const SavingsScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddEditSavingsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.debts,
      builder: (context, state) => const DebtsScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddEditDebtScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.recurring,
      builder: (context, state) => const RecurringScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddEditRecurringScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.categories,
      builder: (context, state) => const CategoriesScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddEditCategoryScreen(),
        ),
      ],
    ),
  ],
);
