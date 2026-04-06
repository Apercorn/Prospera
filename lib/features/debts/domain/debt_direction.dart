enum DebtDirection {
  youOwe,
  owedToYou;

  String get label => switch (this) {
    youOwe => 'You Owe',
    owedToYou => 'Owed to You',
  };

  String get value => switch (this) {
    youOwe => 'owe',
    owedToYou => 'owed',
  };
}
