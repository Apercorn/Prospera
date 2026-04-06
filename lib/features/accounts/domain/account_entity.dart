import 'account_type.dart';

class AccountEntity {
  final int id;
  final String name;
  final AccountType type;
  final double balance;
  final String currencyCode;
  final int colorValue;
  final int iconCode;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const AccountEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.currencyCode = 'USD',
    required this.colorValue,
    required this.iconCode,
    required this.createdAt,
    this.syncedAt,
  });
}
