import '../../../core/database/daos/recurring_dao.dart';
import '../../../core/di/injection.dart';

class RecurringRepository {
  final RecurringDao _dao = getIt<RecurringDao>();

  RecurringDao get dao => _dao;
}
