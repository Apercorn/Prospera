import '../../../core/database/daos/budgets_dao.dart';
import '../../../core/di/injection.dart';

class BudgetRepository {
  final BudgetsDao _dao = getIt<BudgetsDao>();

  BudgetsDao get dao => _dao;
}
