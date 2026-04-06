import 'debt_direction.dart';

class DebtEntity {
  final int id;
  final String counterpartyName;
  final double totalAmount;
  final double remainingAmount;
  final double? interestRate;
  final DateTime? dueDate;
  final DebtDirection direction;
  final String note;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const DebtEntity({
    required this.id,
    required this.counterpartyName,
    required this.totalAmount,
    required this.remainingAmount,
    this.interestRate,
    this.dueDate,
    required this.direction,
    this.note = '',
    required this.createdAt,
    this.syncedAt,
  });

  double get paidPercentage =>
      totalAmount > 0
          ? ((totalAmount - remainingAmount) / totalAmount).clamp(0.0, 1.0)
          : 0.0;
}
