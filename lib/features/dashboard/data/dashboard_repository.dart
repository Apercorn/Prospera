import '../../../core/database/daos/accounts_dao.dart';
import '../../../core/database/daos/transactions_dao.dart';
import '../../../core/di/injection.dart';

class DashboardRepository {
  final AccountsDao _accountsDao = getIt<AccountsDao>();
  final TransactionsDao _transactionsDao = getIt<TransactionsDao>();

  AccountsDao get accountsDao => _accountsDao;
  TransactionsDao get transactionsDao => _transactionsDao;
}
