class DashboardSummary {
  final double totalBalance;
  final double totalIncome;
  final double totalExpenses;
  final double deficit;

  const DashboardSummary({
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.deficit,
  });

  static const empty = DashboardSummary(
    totalBalance: 0,
    totalIncome: 0,
    totalExpenses: 0,
    deficit: 0,
  );
}
