import '../../../core/database/daos/accounts_dao.dart';
import '../../../core/di/injection.dart';

class AccountRepository {
  final AccountsDao _dao = getIt<AccountsDao>();

  AccountsDao get dao => _dao;
}
