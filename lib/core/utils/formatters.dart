import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _timeOnly = DateFormat('h:mm a');

  static String formatShortDate(DateTime date) => _shortDate.format(date);
  static String formatDateTime(DateTime date) => _dateTime.format(date);
  static String formatTime(DateTime date) => _timeOnly.format(date);

  static String formatRelativeDate(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return _shortDate.format(date);
  }

  static String formatDaysRemaining(DateTime expiryDate, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final target = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final diffDays = target.difference(today).inDays;

    if (diffDays < 0) {
      final overdue = diffDays.abs();
      return overdue == 1 ? 'Expired 1 day ago' : 'Expired $overdue days ago';
    }
    if (diffDays == 0) return 'Expires today';
    if (diffDays == 1) return 'Expires tomorrow';
    if (diffDays <= 30) return 'Expires in $diffDays days';
    final months = (diffDays / 30).floor();
    return months == 1 ? 'Valid (~1 month left)' : 'Valid (~$months months left)';
  }
}
