import 'package:test/test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'datetime_timezones.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  test('same instant, different calendar dates', () {
    final utc = parseUtcStrict('2026-12-31T21:55:00Z');
    expect(utc.formatInZone('Africa/Cairo'), '2026-12-31 23:55');
    expect(utc.formatInZone('Asia/Riyadh'), '2027-01-01 00:55');
    expect(utc.formatInZone('Europe/London'), '2026-12-31 21:55');
    expect(utc.utcIso, '2026-12-31T21:55:00.000Z');
  });
  test('strict UTC contract rejects overflow and missing zone', () {
    for (final raw in [
      '2026-02-30T12:00:00Z', '2026-12-31T24:00:00Z',
      '2026-12-31T21:55:00', '2026-12-31T21:55:00+00:00',
      '2026-12-31T21:55:60Z',
    ]) {
      expect(() => parseUtcStrict(raw), throwsFormatException);
    }
    expect(parseUtcStrict('2024-02-29T00:00:00.123Z').millisecond, 123);
  });
  test('Cairo half-open UTC boundaries', () {
    final r = bankDayRange(2026, 12, 31, tz.getLocation('Africa/Cairo'));
    expect(r.start, DateTime.utc(2026, 12, 30, 22));
    expect(r.end, DateTime.utc(2026, 12, 31, 22));
    expect(() => bankDayRange(2026, 2, 30, tz.getLocation('Africa/Cairo')),
        throwsArgumentError);
  });
  test('DST spring forward and fall back', () {
    final ny = tz.getLocation('America/New_York');
    final spring = bankDayRange(2026, 3, 8, ny);
    final fall = bankDayRange(2026, 11, 1, ny);
    expect(spring.end.difference(spring.start).inHours, 23);
    expect(fall.end.difference(fall.start).inHours, 25);
  });
}
