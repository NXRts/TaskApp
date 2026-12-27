import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _dayDateFormat = DateFormat('EEEE, d MMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('d MMM');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static const List<String> _indonesianDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _indonesianMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String formatFullDate(DateTime dateTime) {
    return _dayDateFormat.format(dateTime);
  }

  static String formatShortDate(DateTime dateTime) {
    return _shortDateFormat.format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  /// Formats date and time in Indonesian: `Minggu, 27 Des 2026 • 16:22`.
  static String formatIndonesianDayDateTime(DateTime dateTime) {
    final dayName = _indonesianDays[dateTime.weekday - 1];
    final monthName = _indonesianMonths[dateTime.month - 1];
    return '$dayName, ${dateTime.day} $monthName ${dateTime.year} • ${formatTime(dateTime)}';
  }

  /// Formats how many days ago a completed task was finished.
  static String formatCompletedRelative(
    DateTime? completedAt, {
    DateTime? now,
  }) {
    if (completedAt == null) return 'Selesai';
    final reference = now ?? DateTime.now();
    final todayDate = DateTime(reference.year, reference.month, reference.day);
    final completedDate =
        DateTime(completedAt.year, completedAt.month, completedAt.day);
    final daysAgo = todayDate.difference(completedDate).inDays;

    if (daysAgo <= 0) {
      return 'Selesai hari ini';
    }
    return 'Selesai $daysAgo hari lalu';
  }

  static String formatDeadlineCountdown(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now);

    if (difference.isNegative) {
      final passed = now.difference(dueDate);
      if (passed.inDays > 0) {
        return 'Terlewat ${passed.inDays} hari';
      } else if (passed.inHours > 0) {
        return 'Terlewat ${passed.inHours} jam';
      } else {
        return 'Terlewat ${passed.inMinutes} menit';
      }
    }

    if (difference.inDays == 0) {
      if (dueDate.day == now.day) {
        if (difference.inHours > 0) {
          return 'Hari ini (${difference.inHours} jam lagi)';
        } else {
          return 'Hari ini (${difference.inMinutes} menit lagi)';
        }
      } else {
        return 'Besok, ${formatTime(dueDate)}';
      }
    } else if (difference.inDays == 1) {
      return 'Besok, ${formatTime(dueDate)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lagi';
    } else {
      return formatShortDate(dueDate);
    }
  }
}

