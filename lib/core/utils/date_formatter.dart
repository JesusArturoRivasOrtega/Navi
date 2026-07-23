import 'package:intl/intl.dart';

abstract class DateFormatter {
  static String _safeFormat(DateTime date, String pattern) {
    try {
      return DateFormat(pattern, 'es_MX').format(date);
    } catch (_) {
      try {
        return DateFormat(pattern, 'es').format(date);
      } catch (_) {
        return DateFormat(pattern).format(date);
      }
    }
  }

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Hace un momento';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes}m';
    if (diff.inHours < 24) return 'Hace ${diff.inHours}h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays}d';

    return _safeFormat(date, 'd MMM');
  }

  static String formatDate(DateTime date) {
    return _safeFormat(date, "d 'de' MMMM 'de' yyyy");
  }

  static String formatShortDate(DateTime date) {
    return _safeFormat(date, 'd MMM yyyy');
  }

  static String dayOfWeek(DateTime date) {
    return _safeFormat(date, "EEEE, d 'de' MMMM yyyy");
  }

  static String formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    }
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}