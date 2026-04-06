import '../../../core/database/daos/debts_dao.dart';
import '../../../core/di/injection.dart';

class DebtRepository {
  final DebtsDao _dao = getIt<DebtsDao>();

  DebtsDao get dao => _dao;
}
