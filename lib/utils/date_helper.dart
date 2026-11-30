import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      final startDay = DateFormat('dd').format(start);
      final endPart = DateFormat('dd MMM yyyy').format(end);
      return '$startDay - $endPart';
    }
    if (start.year == end.year) {
      final startPart = DateFormat('dd MMM').format(start);
      final endPart = DateFormat('dd MMM yyyy').format(end);
      return '$startPart - $endPart';
    }
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}
