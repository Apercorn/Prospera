enum AccountType {
  checking,
  savings;

  String get label => switch (this) {
    checking => 'Checking',
    savings => 'Savings',
  };
}
