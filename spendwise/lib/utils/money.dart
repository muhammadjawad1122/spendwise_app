/// The currency the user chose. It is set when the user logs in or changes it.
class Money {
  static String code = 'PKR';

  static const Map<String, String> names = {
    'PKR': 'Pakistani Rupee',
    'USD': 'US Dollar',
    'EUR': 'Euro',
    'GBP': 'British Pound',
    'INR': 'Indian Rupee',
    'AED': 'UAE Dirham',
    'SAR': 'Saudi Riyal',
    'TRY': 'Turkish Lira',
    'CNY': 'Chinese Yuan',
  };

  static const Map<String, String> symbols = {
    'PKR': 'Rs',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'AED': 'AED',
    'SAR': 'SAR',
    'TRY': '₺',
    'CNY': '¥',
  };

  static String symbolOf(String c) => symbols[c] ?? c;
  static String get symbol => symbolOf(code);

  /// 12000 -> "Rs 12,000" (PKR) or "$12,000" (USD). Negative: "-Rs 500".
  static String format(num value) {
    final negative = value < 0;
    final digits = value.abs().round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final sym = symbol;
    final gap = RegExp(r'^[A-Za-z]+$').hasMatch(sym) ? ' ' : '';
    return '${negative ? '-' : ''}$sym$gap$buffer';
  }
}
