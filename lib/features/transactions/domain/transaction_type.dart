enum TransactionType {
  income,
  expense;

  String get label => switch (this) {
    income => 'Income',
    expense => 'Expense',
  };
}
