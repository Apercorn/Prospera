enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly;

  String get label => switch (this) {
    daily => 'Daily',
    weekly => 'Weekly',
    monthly => 'Monthly',
    yearly => 'Yearly',
  };
}
