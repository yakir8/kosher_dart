/// Tests for candle lighting on a night that ends Shabbos or Yom Tov, Chanukah's nights and Israel (#90), and for
/// [ZmanimCalendar.isAssurBemlacha] checking the right day (#91). Times are compared in UTC; the local time is in the
/// comment, checked against Hebcal and chabad.org.
library;

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  final brooklyn = GeoLocation.setLocation('Brooklyn', 40.65, -73.95, DateTime.utc(2026, 1, 1));

  String? candles(DateTime date, {GeoLocation? location, bool inIsrael = false}) {
    final zc = ComplexZmanimCalendar.intGeoLocation(location ?? brooklyn)..setCalendar(date);
    final t = zc.getCandleLighting(inIsrael: inIsrael)?.toUtc();
    return t == null ? null : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  group('a night that ends Shabbos or Yom Tov: at tzais', () {
    test('Rosh Hashana on Shabbos, the second night', () {
      // 19:50 in Brooklyn (Hebcal 7:51 pm).
      expect(candles(DateTime.utc(2026, 9, 12)), '23:50');
    });

    test('the second night of Pesach', () {
      // 20:25 in Brooklyn (chabad.org: after 8:25 pm).
      expect(candles(DateTime.utc(2027, 4, 22)), '00:25');
    });

    test('Saturday night of Chanukah', () {
      // 17:13 in Brooklyn, when Shabbos ends.
      expect(candles(DateTime.utc(2026, 12, 5)), '22:13');
    });
  });

  group('Chanukah', () {
    test('a weeknight keeps its time', () {
      // 16:51 in Brooklyn.
      expect(candles(DateTime.utc(2026, 12, 7)), '21:51');
    });

    test('no candles after the eighth day', () {
      // 2 Teves 5787, the eighth day, is a Shabbos.
      expect(candles(DateTime.utc(2026, 12, 12)), isNull);
    });
  });

  test('Israel has no second night of Yom Tov', () {
    final jerusalem = GeoLocation.setLocation('Jerusalem', 31.78, 35.22, DateTime.utc(2026, 9, 26));
    // The first day of Succos, a Shabbos: Chol Hamoed follows in Israel.
    expect(candles(DateTime.utc(2026, 9, 26), location: jerusalem, inIsrael: true), isNull);
    expect(candles(DateTime.utc(2026, 9, 26), location: jerusalem), isNotNull);
  });

  group('isAssurBemlacha checks the day itself', () {
    bool assur(DateTime noon) {
      final zc = ComplexZmanimCalendar.intGeoLocation(
          GeoLocation.setLocation('Brooklyn', 40.65, -73.95, noon))
        ..setCalendar(noon);
      return zc.isAssurBemlacha(noon, zc.getTzais()!, false);
    }

    test('Shabbos in March', () => expect(assur(DateTime(2026, 3, 14, 12)), isTrue));
    test('Shabbos Rosh Hashana', () => expect(assur(DateTime(2026, 9, 12, 12)), isTrue));
    test('Shabbos in December no longer throws', () => expect(assur(DateTime(2026, 12, 5, 12)), isTrue));
    test('a Tuesday', () => expect(assur(DateTime(2026, 4, 14, 12)), isFalse));
  });
}
