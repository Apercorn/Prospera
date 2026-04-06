class BudgetEntity {
  final int id;
  final int categoryId;
  final double targetAmount;
  final String period; // weekly, monthly, yearly
  final DateTime startDate;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.targetAmount,
    required this.period,
    required this.startDate,
    required this.createdAt,
    this.syncedAt,
  });
}
