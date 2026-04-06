import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/debt_repository.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepository();
});

// TODO: Add stream/async providers for debt lists
