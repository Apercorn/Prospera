class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  static String formatSigned(double amount) {
    final prefix = amount >= 0 ? '+' : '';
    return '$prefix\$${amount.abs().toStringAsFixed(2)}';
  }
}
