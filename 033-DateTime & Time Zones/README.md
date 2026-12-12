# DateTime & Time Zones

Practical Dart helpers for Flutter, banking and ERP. All data is fictional.

## Run
Create a Dart project (`dart create -t console time_demo`), copy both Dart files to its root, then run:

```sh
dart pub add intl timezone
dart pub add --dev test
dart run datetime_timezones.dart
dart test datetime_timezones_test.dart
```

For Flutter use the same helpers after initializing IANA data. The sample uses bundled data; consult the package browser initialization docs if needed.

## Production notes
- Server assigns authoritative timestamps, business dates and expiry. Keep date-only fields separate.
- Parser accepts only seconds and optional three-digit milliseconds with uppercase Z. Other ISO representations are outside this contract. Agree on precision with your backend.
- Calendar windows are half-open (start inclusive, end exclusive). Accounting reports use the stored business date. Define a policy for ambiguous or nonexistent local boundaries and schedules.
- Use server-validated idempotency keys, unique transaction IDs, synchronized clocks and Stopwatch for elapsed durations.
- No real transfer is submitted. Tests are provided; this is not a banking certification.

## References
- https://api.dart.dev/dart-core/DateTime-class.html
- https://pub.dev/packages/timezone
- https://www.postgresql.org/docs/current/datatype-datetime.html
- https://www.qnb.com.eg/sites/qnb/qnbegypt/page/ar/ardaylightsaving.html

Ahmed Hussein — Senior Flutter Developer
