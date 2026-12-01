import 'package:intl/intl.dart';

class DateHelper {
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      String startDay = DateFormat('dd').format(start);
      String endPart = DateFormat('dd MMM yyyy').format(end);
      return '$startDay - $endPart';
    }
    if (start.year == end.year) {
      String startPart = DateFormat('dd MMM').format(start);
      String endPart = DateFormat('dd MMM yyyy').format(end);
      return '$startPart - $endPart';
    }
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  static String getGreeting() {
    int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}
