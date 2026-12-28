/// Currency formatting helpers (zero extra package dependencies).
class CurrencyFormatter {
  CurrencyFormatter._();

  static String formatCents(int cents, {String symbol = '\$', bool showSign = false}) {
    final isNegative = cents < 0;
    final absCents = cents.abs();
    final dollars = absCents ~/ 100;
    final remainder = absCents % 100;

    final digits = dollars.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    final sign = isNegative ? '-' : (showSign ? '+' : '');
    final paddedCents = remainder.toString().padLeft(2, '0');
    return '$sign$symbol$buffer.$paddedCents';
  }
}
