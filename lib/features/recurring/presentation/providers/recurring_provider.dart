import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/recurring_repository.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository();
});

// TODO: Add stream/async providers for recurring transactions
