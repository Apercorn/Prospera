import 'transaction_type.dart';

class TransactionEntity {
  final int id;
  final int accountId;
  final int categoryId;
  final double amount;
  final TransactionType type;
  final String note;
  final DateTime date;
  final int? recurringId;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const TransactionEntity({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.type,
    this.note = '',
    required this.date,
    this.recurringId,
    required this.createdAt,
    this.syncedAt,
  });
}
