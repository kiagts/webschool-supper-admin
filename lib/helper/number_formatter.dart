import 'package:intl/intl.dart';

class NumberFormatter {
  static String formatWithSeparator(double value) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(value);
  }
}
