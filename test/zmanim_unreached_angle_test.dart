/// Tests that a morning zman is null when the sun does not reach its angle that day, as the evening ones are (#89):
/// alos in a northern summer, sunrise in a polar night. Expected values checked against KosherJava and Hebcal.
library;

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  ComplexZmanimCalendar at(String name, double lat, double lon, DateTime date) =>
      ComplexZmanimCalendar.intGeoLocation(GeoLocation.setLocation(name, lat, lon, date))..setCalendar(date);

  test('London at midsummer has no alos or tzais of 16.1°', () {
    final zc = at('London', 51.5074, -0.1278, DateTime.utc(2026, 6, 21));
    expect(zc.getAlos16Point1Degrees(), isNull);
    expect(zc.getTzais16Point1Degrees(), isNull);
    expect(zc.getSunrise(), isNotNull);
  });

  test('London in winter has both', () {
    final zc = at('London', 51.5074, -0.1278, DateTime.utc(2026, 12, 21));
    expect(zc.getAlos16Point1Degrees(), isNotNull);
    expect(zc.getTzais16Point1Degrees(), isNotNull);
  });

  test('Tromsø in the polar night has no sunrise or sunset', () {
    final zc = at('Tromsø', 69.6492, 18.9553, DateTime.utc(2026, 1, 1));
    expect(zc.getSeaLevelSunrise(), isNull);
    expect(zc.getSeaLevelSunset(), isNull);
  });

  test('sunrise and sunset are null on the same days, from 60°S to 60°N', () {
    for (var lat = -60.0; lat <= 60; lat += 5) {
      for (var d = DateTime.utc(2026, 1, 1); d.year == 2026; d = d.add(const Duration(days: 7))) {
        final zc = at('lat $lat', lat, 35, d);
        expect(zc.getSeaLevelSunrise() == null, zc.getSeaLevelSunset() == null, reason: '$lat $d');
        expect(zc.getAlos16Point1Degrees() == null, zc.getTzais16Point1Degrees() == null, reason: '$lat $d');
      }
    }
  });

  test('Jerusalem has every morning zman all year', () {
    for (var d = DateTime.utc(2026, 1, 1); d.year == 2026; d = d.add(const Duration(days: 1))) {
      final zc = at('Jerusalem', 31.78, 35.22, d);
      expect(zc.getAlosHashachar(), isNotNull, reason: '$d');
      expect(zc.getAlos72(), isNotNull, reason: '$d');
      expect(zc.getMisheyakir10Point2Degrees(), isNotNull, reason: '$d');
      expect(zc.getSunrise(), isNotNull, reason: '$d');
    }
  });
}
