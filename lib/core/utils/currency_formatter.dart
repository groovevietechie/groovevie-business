import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Nigerian Naira formatter
  static final _formatter = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  // Format amount to Naira
  static String format(double amount) {
    return _formatter.format(amount);
  }

  // Format without symbol (just the number)
  static String formatWithoutSymbol(double amount) {
    return NumberFormat('#,##0.00', 'en_NG').format(amount);
  }

  // Get currency symbol
  static String get symbol => '₦';
}
