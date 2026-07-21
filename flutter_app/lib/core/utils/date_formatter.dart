import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String formatDate(DateTime date) =>
      DateFormat('d MMMM yyyy').format(date);

  static String formatDateShort(DateTime date) =>
      DateFormat('d MMM').format(date);

  static String formatTime(DateTime dateTime) =>
      DateFormat('h:mm a').format(dateTime);

  static String formatTimeFromString(String time) {
    // time is in HH:mm format e.g. '21:00'
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final dt = DateTime(2000, 1, 1, hour, minute);
    return DateFormat('h:mm a').format(dt);
  }

  static String formatDateTime(DateTime dt) =>
      DateFormat('d MMM yyyy, h:mm a').format(dt);

  static String getDayName(int weekday) {
    // weekday: 1=Monday ... 7=Sunday
    const days = [
      'Isnin',
      'Selasa',
      'Rabu',
      'Khamis',
      'Jumaat',
      'Sabtu',
      'Ahad',
    ];
    return days[(weekday - 1) % 7];
  }

  static int getDayWeekdayIndex(String day) {
    // Returns 1-7 (1=Monday) for use with DateTime.weekday
    const days = [
      'Ahad',
      'Isnin',
      'Selasa',
      'Rabu',
      'Khamis',
      'Jumaat',
      'Sabtu',
    ];
    final idx = days.indexOf(day);
    if (idx == 0) return 7; // Ahad = Sunday = 7
    return idx; // Isnin=1 ... Sabtu=6
  }

  static DateTime todayAt(String time) {
    final now = DateTime.now();
    final parts = time.split(':');
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  static String reminderLabel(int minutes) {
    if (minutes < 60) return '$minutes minit sebelum';
    return '${minutes ~/ 60} jam sebelum';
  }

  static String relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru sahaja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return formatDate(dt);
  }

  static String timeToDisplay(String hhmm) {
    try {
      return formatTimeFromString(hhmm);
    } catch (_) {
      return hhmm;
    }
  }
}
