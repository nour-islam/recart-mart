/// Formats an amount in Egyptian pounds with thousands separators,
/// e.g. formatPrice(12999) -> 'EGP 12,999'.
String formatPrice(int price) {
  final digits = price.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  final sign = price < 0 ? '-' : '';
  return 'EGP $sign$buffer';
}
