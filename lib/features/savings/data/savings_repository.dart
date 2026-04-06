import '../../../core/database/daos/savings_dao.dart';
import '../../../core/di/injection.dart';

class SavingsRepository {
  final SavingsDao _dao = getIt<SavingsDao>();

  SavingsDao get dao => _dao;
}
