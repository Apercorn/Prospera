import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

// TODO: Add stream/async providers for budget lists
