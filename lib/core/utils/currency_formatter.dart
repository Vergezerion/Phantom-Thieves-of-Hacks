import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format price per kg (e.g. "Gratis" if 0, or "Rp 2.000 / kg")
  static String formatPrice(double price) {
    if (price <= 0) {
      return 'Gratis (Free)';
    }
    return '${_rupiahFormat.format(price)} / kg';
  }

  /// Format standard nominal
  static String formatNominal(double amount) {
    return _rupiahFormat.format(amount);
  }

  /// Format date (e.g., 29 Nov 2026, 14:30)
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(dateTime);
  }

  /// Format short date
  static String formatDate(DateTime dateTime) {
    return DateFormat('d MMMM yyyy', 'id_ID').format(dateTime);
  }
}
