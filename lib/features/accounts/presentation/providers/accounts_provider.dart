import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository();
});

final allAccountsProvider = StreamProvider<List<Account>>((ref) {
  return ref.watch(accountRepositoryProvider).dao.watchAll();
});

final addAccountProvider = Provider<Future<int> Function(AccountsCompanion)>((
  ref,
) {
  final repo = ref.watch(accountRepositoryProvider);
  return (companion) => repo.dao.insertAccount(companion);
});

final deleteAccountProvider = Provider<Future<int> Function(int)>((ref) {
  final repo = ref.watch(accountRepositoryProvider);
  return (id) => repo.dao.deleteAccount(id);
});
