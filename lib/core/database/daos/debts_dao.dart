import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/debts_table.dart';

part 'debts_dao.g.dart';

@DriftAccessor(tables: [Debts])
class DebtsDao extends DatabaseAccessor<AppDatabase> with _$DebtsDaoMixin {
  DebtsDao(super.db);

  Stream<List<Debt>> watchAll() => select(debts).watch();

  Future<List<Debt>> getAll() => select(debts).get();

  Future<List<Debt>> getByDirection(String direction) =>
      (select(debts)..where((d) => d.direction.equals(direction))).get();

  Future<int> insertDebt(DebtsCompanion entry) => into(debts).insert(entry);

  Future<bool> updateDebt(Debt entry) => update(debts).replace(entry);

  Future<int> deleteDebt(int id) =>
      (delete(debts)..where((d) => d.id.equals(id))).go();
}
