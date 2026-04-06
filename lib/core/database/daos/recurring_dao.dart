import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/recurring_transactions_table.dart';
import '../tables/accounts_table.dart';
import '../tables/categories_table.dart';

part 'recurring_dao.g.dart';

@DriftAccessor(tables: [RecurringTransactions, Accounts, Categories])
class RecurringDao extends DatabaseAccessor<AppDatabase>
    with _$RecurringDaoMixin {
  RecurringDao(super.db);

  Stream<List<RecurringTransaction>> watchAll() =>
      select(recurringTransactions).watch();

  Stream<List<RecurringTransaction>> watchActive() =>
      (select(recurringTransactions)
        ..where((r) => r.isActive.equals(true))).watch();

  Future<List<RecurringTransaction>> getAll() =>
      select(recurringTransactions).get();

  Future<List<RecurringTransaction>> getDue(DateTime before) =>
      (select(recurringTransactions)..where(
        (r) =>
            r.isActive.equals(true) & r.nextDate.isSmallerOrEqualValue(before),
      )).get();

  Future<int> insertRecurring(RecurringTransactionsCompanion entry) =>
      into(recurringTransactions).insert(entry);

  Future<bool> updateRecurring(RecurringTransaction entry) =>
      update(recurringTransactions).replace(entry);

  Future<int> deleteRecurring(int id) =>
      (delete(recurringTransactions)..where((r) => r.id.equals(id))).go();
}
