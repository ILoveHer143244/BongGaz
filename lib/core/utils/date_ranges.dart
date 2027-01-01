/// The periods sales, history and expenses can be grouped by.
enum ReportPeriod { day, week, month }

extension ReportPeriodLabel on ReportPeriod {
  String get label => switch (this) {
    ReportPeriod.day => 'Day',
    ReportPeriod.week => 'Week',
    ReportPeriod.month => 'Month',
  };
}

/// A time range that includes [start] and excludes [end].
class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime time) => !time.isBefore(start) && time.isBefore(end);

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// The day, week (Monday to Sunday) or month that [anchor] falls in.
DateRange rangeFor(ReportPeriod period, DateTime anchor) {
  final day = DateTime(anchor.year, anchor.month, anchor.day);
  switch (period) {
    case ReportPeriod.day:
      return DateRange(day, DateTime(day.year, day.month, day.day + 1));
    case ReportPeriod.week:
      final monday = DateTime(
        day.year,
        day.month,
        day.day - (day.weekday - DateTime.monday),
      );
      return DateRange(
        monday,
        DateTime(monday.year, monday.month, monday.day + 7),
      );
    case ReportPeriod.month:
      return DateRange(
        DateTime(day.year, day.month),
        DateTime(day.year, day.month + 1),
      );
  }
}

/// Moves [anchor] by [steps] periods (negative goes back in time).
DateTime shiftAnchor(ReportPeriod period, DateTime anchor, int steps) {
  switch (period) {
    case ReportPeriod.day:
      return DateTime(anchor.year, anchor.month, anchor.day + steps);
    case ReportPeriod.week:
      return DateTime(anchor.year, anchor.month, anchor.day + 7 * steps);
    case ReportPeriod.month:
      return DateTime(anchor.year, anchor.month + steps);
  }
}
