class Date {
  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String monthYear(DateTime date) {
    return '${monthNames[date.month - 1]} ${date.year}';
  }

  static String shortDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
