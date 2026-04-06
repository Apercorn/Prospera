import '../../../core/database/daos/transactions_dao.dart';
import '../../../core/di/injection.dart';

class TransactionRepository {
  final TransactionsDao _dao = getIt<TransactionsDao>();

  TransactionsDao get dao => _dao;
}
