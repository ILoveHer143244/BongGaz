import 'package:intl/intl.dart';

import 'date_ranges.dart';

final DateFormat _date = DateFormat('MMM d, y');
final DateFormat _dateTime = DateFormat('MMM d, y · h:mm a');
final DateFormat _time = DateFormat('h:mm a');
final DateFormat _dayHeader = DateFormat('EEEE, MMM d, y');
final DateFormat _month = DateFormat('MMMM y');
final DateFormat _shortDay = DateFormat('MMM d');

String formatDate(DateTime d) => _date.format(d);
String formatDateTime(DateTime d) => _dateTime.format(d);
String formatTime(DateTime d) => _time.format(d);
String formatDayHeader(DateTime d) => _dayHeader.format(d);

/// "Thursday, Dec 11, 2026", "Dec 7 – Dec 13, 2026" or "December 2026".
String formatPeriod(ReportPeriod period, DateRange range) {
  switch (period) {
    case ReportPeriod.day:
      return _dayHeader.format(range.start);
    case ReportPeriod.week:
      final last = range.end.subtract(const Duration(days: 1));
      return '${_shortDay.format(range.start)} – ${_date.format(last)}';
    case ReportPeriod.month:
      return _month.format(range.start);
  }
}

/// 11.0 -> "11kg", 2.8 -> "2.8kg".
String formatKg(double kg) =>
    kg == kg.roundToDouble() ? '${kg.toInt()}kg' : '${kg}kg';

/// "Today", "Tomorrow", "Yesterday" or the date.
String friendlyDate(DateTime d, {DateTime? now}) {
  final today = now ?? DateTime.now();
  // UTC dates so a daylight-saving change can't make a day 23 hours long.
  final a = DateTime.utc(d.year, d.month, d.day);
  final b = DateTime.utc(today.year, today.month, today.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return _date.format(d);
}
