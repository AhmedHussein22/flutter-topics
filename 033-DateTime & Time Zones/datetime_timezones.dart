import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Contract: seconds, optional milliseconds, uppercase Z.
DateTime parseUtcStrict(String raw) {
  final pattern = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{3})?Z$');
  if (!pattern.hasMatch(raw)) {
    throw FormatException('Expected canonical UTC timestamp', raw);
  }
  final parsed = DateTime.parse(raw);
  final expected = raw.length == 20
      ? raw.substring(0, 19) + '.000Z'
      : raw;
  if (parsed.toIso8601String() != expected) {
    throw FormatException('Invalid calendar or clock value', raw);
  }
  return parsed;
}

extension BankTimeX on DateTime {
  String get utcIso => toUtc().toIso8601String();
  DateTime get deviceLocal => toLocal();
  tz.TZDateTime inZone(String zoneId) =>
      tz.TZDateTime.from(this, tz.getLocation(zoneId));
  String formatInZone(String zoneId) =>
      DateFormat('yyyy-MM-dd HH:mm', 'en').format(inZone(zoneId));
}

// Calendar-day report window, not accounting posting date.
// Assumes unambiguous local midnight in the chosen zone.
({DateTime start, DateTime end}) bankDayRange(
    int y, int m, int d, tz.Location zone) {
  final date = DateTime.utc(y, m, d);
  if (date.year != y || date.month != m || date.day != d) {
    throw ArgumentError('Invalid calendar date');
  }
  final start = tz.TZDateTime(zone, y, m, d);
  final end = tz.TZDateTime(zone, y, m, d + 1);
  return (start: start.toUtc(), end: end.toUtc());
}

// Device time is optional telemetry, not authoritative.
Map<String, Object> transferRequest(DateTime observedAt) => {
  'recipientId': 'ACC-42',
  'amountMinor': 250000,
  'currency': 'EGP',
  'clientObservedAt': observedAt.utcIso,
};

void main() {
  tzdata.initializeTimeZones();
  final cairo = tz.getLocation('Africa/Cairo');
  final instant = tz.TZDateTime(cairo, 2026, 12, 31, 23, 55).toUtc();
  print(jsonEncode(transferRequest(instant)));
  final response = {
    'createdAtUtc': '2026-12-31T21:55:00Z',
    'businessDate': '2026-12-31',
    'bankZone': 'Africa/Cairo',
  };
  final utc = parseUtcStrict(response['createdAtUtc']!);
  for (final zone in ['Africa/Cairo', 'Asia/Riyadh', 'Europe/London']) {
    print('$zone: ' + utc.formatInZone(zone));
  }
  print(utc.deviceLocal);
  print(response['businessDate']);
  final range = bankDayRange(2026, 12, 31, cairo);
  print([range.start.utcIso, range.end.utcIso]);

  final watch = Stopwatch()..start();
  utc.formatInZone('Africa/Cairo');
  watch.stop();
  print(watch.elapsedMicroseconds);
}
