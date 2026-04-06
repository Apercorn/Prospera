import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/savings_goals_table.dart';

part 'savings_dao.g.dart';

@DriftAccessor(tables: [SavingsGoals])
class SavingsDao extends DatabaseAccessor<AppDatabase> with _$SavingsDaoMixin {
  SavingsDao(super.db);

  Stream<List<SavingsGoal>> watchAll() => select(savingsGoals).watch();

  Future<List<SavingsGoal>> getAll() => select(savingsGoals).get();

  Future<int> insertGoal(SavingsGoalsCompanion entry) =>
      into(savingsGoals).insert(entry);

  Future<bool> updateGoal(SavingsGoal entry) =>
      update(savingsGoals).replace(entry);

  Future<int> deleteGoal(int id) =>
      (delete(savingsGoals)..where((s) => s.id.equals(id))).go();
}
