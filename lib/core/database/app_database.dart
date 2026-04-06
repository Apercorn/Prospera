import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/accounts_table.dart';
import 'tables/transactions_table.dart';
import 'tables/categories_table.dart';
import 'tables/budgets_table.dart';
import 'tables/savings_goals_table.dart';
import 'tables/debts_table.dart';
import 'tables/recurring_transactions_table.dart';

import 'daos/accounts_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/budgets_dao.dart';
import 'daos/savings_dao.dart';
import 'daos/debts_dao.dart';
import 'daos/recurring_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Accounts,
    Transactions,
    Categories,
    Budgets,
    SavingsGoals,
    Debts,
    RecurringTransactions,
  ],
  daos: [
    AccountsDao,
    TransactionsDao,
    CategoriesDao,
    BudgetsDao,
    SavingsDao,
    DebtsDao,
    RecurringDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(accounts, accounts.description);
        await m.addColumn(transactions, transactions.taxAmount);
        await _seedDefaultCategories();
      }
    },
  );

  Future<void> _seedDefaultCategories() async {
    final count =
        await (selectOnly(categories)..addColumns([
          categories.id.count(),
        ])).map((row) => row.read(categories.id.count())).getSingle();
    if ((count ?? 0) > 0) return;

    final defaults = <CategoriesCompanion>[
      CategoriesCompanion.insert(
        name: 'Food & Dining',
        type: 'expense',
        iconCode: Value(0xe532),
        colorValue: Value(0xFFFF7043),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Transport',
        type: 'expense',
        iconCode: Value(0xe1d5),
        colorValue: Value(0xFF42A5F5),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Shopping',
        type: 'expense',
        iconCode: Value(0xf37d),
        colorValue: Value(0xFFAB47BC),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Housing',
        type: 'expense',
        iconCode: Value(0xe318),
        colorValue: Value(0xFF66BB6A),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Health',
        type: 'expense',
        iconCode: Value(0xe3f0),
        colorValue: Value(0xFFEF5350),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Education',
        type: 'expense',
        iconCode: Value(0xe559),
        colorValue: Value(0xFFFFA726),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Entertainment',
        type: 'expense',
        iconCode: Value(0xe40e),
        colorValue: Value(0xFF26C6DA),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Utilities',
        type: 'expense',
        iconCode: Value(0xe29e),
        colorValue: Value(0xFF78909C),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Personal Care',
        type: 'expense',
        iconCode: Value(0xf8a9),
        colorValue: Value(0xFFEC407A),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Gifts & Donations',
        type: 'expense',
        iconCode: Value(0xe4a0),
        colorValue: Value(0xFFFF8A65),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Salary',
        type: 'income',
        iconCode: Value(0xe850),
        colorValue: Value(0xFF4CAF50),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Freelance',
        type: 'income',
        iconCode: Value(0xe8f9),
        colorValue: Value(0xFF66BB6A),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Investments',
        type: 'income',
        iconCode: Value(0xe8e5),
        colorValue: Value(0xFF29B6F6),
        isDefault: Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Other Income',
        type: 'income',
        iconCode: Value(0xe57f),
        colorValue: Value(0xFF9CCC65),
        isDefault: Value(true),
      ),
    ];

    await batch((b) => b.insertAll(categories, defaults));
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'prospera_db');
  }
}
