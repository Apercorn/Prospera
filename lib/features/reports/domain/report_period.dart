enum ReportPeriod {
  week,
  month,
  quarter,
  year;

  String get label => switch (this) {
    week => 'This Week',
    month => 'This Month',
    quarter => 'This Quarter',
    year => 'This Year',
  };
}
