import 'recurrence_frequency.dart';
import '../../transactions/domain/transaction_type.dart';

class RecurringTransactionEntity {
  final int id;
  final int accountId;
  final int categoryId;
  final double amount;
  final TransactionType type;
  final String note;
  final RecurrenceFrequency frequency;
  final DateTime startDate;
  final DateTime nextDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const RecurringTransactionEntity({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.type,
    this.note = '',
    required this.frequency,
    required this.startDate,
    required this.nextDate,
    this.isActive = true,
    required this.createdAt,
    this.syncedAt,
  });
}
