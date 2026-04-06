import '../../../core/database/daos/transactions_dao.dart';
import '../../../core/database/daos/categories_dao.dart';
import '../../../core/di/injection.dart';

class ReportsRepository {
  final TransactionsDao _transactionsDao = getIt<TransactionsDao>();
  final CategoriesDao _categoriesDao = getIt<CategoriesDao>();

  TransactionsDao get transactionsDao => _transactionsDao;
  CategoriesDao get categoriesDao => _categoriesDao;
}
