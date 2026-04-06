import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

final allTransactionsProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).dao.watchAll();
});

/// Watch transactions for a specific month.
final monthTransactionsProvider =
    StreamProvider.family<List<Transaction>, ({int year, int month})>((
      ref,
      key,
    ) {
      return ref
          .watch(transactionRepositoryProvider)
          .dao
          .watchByMonth(key.year, key.month);
    });

/// Get distinct transaction names for autocomplete.
final transactionNamesProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(transactionRepositoryProvider).dao.getDistinctNames();
});

final addTransactionProvider =
    Provider<Future<int> Function(TransactionsCompanion)>((ref) {
      final repo = ref.watch(transactionRepositoryProvider);
      return (companion) => repo.dao.insertTransaction(companion);
    });

final deleteTransactionProvider = Provider<Future<int> Function(int)>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return (id) => repo.dao.deleteTransaction(id);
});
