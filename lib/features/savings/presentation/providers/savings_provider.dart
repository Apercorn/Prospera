import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  return SavingsRepository();
});

// TODO: Add stream/async providers for savings goals
