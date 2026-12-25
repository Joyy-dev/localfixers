class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount, {int decimals = 2}) {
    return '\$${amount.toStringAsFixed(decimals)}';
  }

  static String formatWhole(double amount) {
    return '\$${amount.toStringAsFixed(0)}';
  }
}
