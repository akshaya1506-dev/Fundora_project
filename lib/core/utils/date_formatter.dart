/// Compact date and timestamp formatting helpers.
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String shortDate(DateTime date) {
    final m = _months[date.month - 1];
    return '$m ${date.day}, ${date.year}';
  }

  static String monthDay(DateTime date) {
    final m = _months[date.month - 1];
    return '$m ${date.day}';
  }
}
