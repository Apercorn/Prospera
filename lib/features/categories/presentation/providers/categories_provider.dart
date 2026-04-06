import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final allCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).dao.watchAll();
});

final expenseCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).dao.watchByType('expense');
});

final incomeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).dao.watchByType('income');
});

/// Provider for adding a new category.
final addCategoryProvider = Provider<Future<int> Function(CategoriesCompanion)>(
  (ref) {
    final repo = ref.watch(categoryRepositoryProvider);
    return (companion) => repo.dao.insertCategory(companion);
  },
);

/// Provider for deleting a category.
final deleteCategoryProvider = Provider<Future<int> Function(int)>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return (id) => repo.dao.deleteCategory(id);
});
