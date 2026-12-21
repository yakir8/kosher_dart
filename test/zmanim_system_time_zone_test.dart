/// Zmanim are moments in time: the time zone of the process must not move them, not even on a day whose clocks jump
/// forward at midnight, when that local midnight does not exist.
library;

import 'dart:io';

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

import 'support/print_zmanim.dart' as support;

/// A date that only carries a fixed time zone offset.
class _FixedOffsetDate implements DateTime {
  _FixedOffsetDate(this.timeZoneOffset);

  @override
  final Duration timeZoneOffset;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  // Each zone moves its clocks from 00:00 to 01:00 on the middle date.
  for (final (zone, latitude, longitude, days) in [
    ('America/Santiago', -33.45, -70.6667, ['2024-09-07', '2024-09-08', '2024-09-09']),
    ('America/Havana', 23.1136, -82.3666, ['2024-03-09', '2024-03-10', '2024-03-11']),
  ]) {
    test('$zone gives the same zmanim around its midnight DST change', () async {
      final result = await Process.run(
        Platform.resolvedExecutable,
        ['test/support/print_zmanim.dart', '$latitude', '$longitude', ...days],
        environment: {'TZ': zone},
      );
      expect(result.exitCode, 0, reason: '${result.stderr}');

      final dates = [for (final day in days) DateTime.parse('${day}T00:00:00Z')];
      expect((result.stdout as String).trim(), support.zmanim(latitude, longitude, dates).join(','));
    }, skip: Platform.isWindows ? 'Windows takes the time zone from the system, not from TZ' : false);
  }

  test('setDateTime replaces the time zone offset of the location', () {
    final geo = GeoLocation.setLocation('Apia', -13.8333, -171.7667, DateTime.utc(2025, 6, 1));
    expect(geo.getAntimeridianAdjustment(), 0);

    geo.setDateTime(_FixedOffsetDate(const Duration(hours: 13)));
    expect(geo.getAntimeridianAdjustment(), -1);
  });
}
