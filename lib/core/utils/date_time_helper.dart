import 'package:intl/intl.dart';

class DateTimeHelper {
  static String formatTanggal(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  static String formatWaktu(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
}