import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, h:mm a');
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('h:mm a');

  static String formatDateTime(DateTime value) =>
      _dateTimeFormat.format(value.toLocal());

  static String formatDate(DateTime value) =>
      _dateFormat.format(value.toLocal());

  static String formatTime(DateTime value) =>
      _timeFormat.format(value.toLocal());

  static String relative(DateTime value) {
    final difference = DateTime.now().difference(value);
    if (difference.inMinutes < 1) {
      return 'Just now';
    }
    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours} hr ago';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays} day ago${difference.inDays == 1 ? '' : 's'}';
    }
    return formatDate(value);
  }
}
