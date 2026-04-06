import 'package:get_it/get_it.dart';
import '../database/app_database.dart';
import '../database/daos/accounts_dao.dart';
import '../database/daos/transactions_dao.dart';
import '../database/daos/categories_dao.dart';
import '../database/daos/budgets_dao.dart';
import '../database/daos/savings_dao.dart';
import '../database/daos/debts_dao.dart';
import '../database/daos/recurring_dao.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Database
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // DAOs
  getIt.registerLazySingleton(() => AccountsDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => TransactionsDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => CategoriesDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => BudgetsDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => SavingsDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => DebtsDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => RecurringDao(getIt<AppDatabase>()));
}
