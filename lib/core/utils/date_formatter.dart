class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String formatConversationTimestamp(DateTime dt, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    if (dt.year == reference.year &&
        dt.month == reference.month &&
        dt.day == reference.day) {
      return formatTime(dt);
    }
    return '${_months[dt.month - 1]} ${dt.day}';
  }
}
