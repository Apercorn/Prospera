import '../../../core/database/daos/categories_dao.dart';
import '../../../core/di/injection.dart';

class CategoryRepository {
  final CategoriesDao _dao = getIt<CategoriesDao>();

  CategoriesDao get dao => _dao;
}
