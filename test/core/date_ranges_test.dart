import 'package:flutter_test/flutter_test.dart';
import 'package:bonggaz/core/utils/date_ranges.dart';

void main() {
  // Thursday, 11 Dec 2026, mid-afternoon.
  final anchor = DateTime(2026, 12, 11, 15, 30);

  test('day covers midnight to midnight', () {
    final r = rangeFor(ReportPeriod.day, anchor);
    expect(r.start, DateTime(2026, 12, 11));
    expect(r.end, DateTime(2026, 12, 12));
  });

  test('week runs Monday to Sunday', () {
    final r = rangeFor(ReportPeriod.week, anchor);
    expect(r.start, DateTime(2026, 12, 7));
    expect(r.end, DateTime(2026, 12, 14));
  });

  test('month rolls over the year correctly', () {
    final r = rangeFor(ReportPeriod.month, anchor);
    expect(r.start, DateTime(2026, 12, 1));
    expect(r.end, DateTime(2027, 1, 1));
  });

  test('contains includes start and excludes end', () {
    final r = rangeFor(ReportPeriod.day, anchor);
    expect(r.contains(DateTime(2026, 12, 11)), isTrue);
    expect(r.contains(DateTime(2026, 12, 12)), isFalse);
  });
}
