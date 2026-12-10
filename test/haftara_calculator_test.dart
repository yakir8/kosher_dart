/// Tests for [HaftaraCalculator]: days checked against hebcal's published readings (hebcal.com/leyning, 2026-2033,
/// in Israel and the diaspora), the closing blessing, and a weekday without a haftara.
library;

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  JewishCalendar day(DateTime date, {bool inIsrael = true}) =>
      JewishCalendar.fromDateTime(date)..inIsrael = inIsrael;

  group('the haftara of a day', () {
    const s = HaftaraBlessing.shabbos, f = HaftaraBlessing.festival;
    final cases = <(DateTime, bool, List<String>, HaftaraBlessing?)>[
      (DateTime(2026, 1, 3), true, ['Vayechi'], s),
      (DateTime(2026, 2, 14), true, ['Shabbat Shekalim'], s),
      (DateTime(2026, 2, 28), true, ['Shabbat Zachor'], s),
      (DateTime(2026, 3, 7), true, ['Shabbat Parah'], s),
      (DateTime(2026, 3, 14), true, ['Shabbat HaChodesh'], s),
      (DateTime(2026, 3, 28), true, ['Shabbat HaGadol'], s),
      (DateTime(2026, 4, 2), true, ['Pesach I'], f),
      (DateTime(2026, 4, 4), true, ['Pesach Shabbat Chol ha-Moed'], s),
      (DateTime(2026, 4, 18), true, ['Shabbat Rosh Chodesh'], s),
      (DateTime(2026, 4, 25), true, ['Achrei Mot-Kedoshim'], s),
      (DateTime(2026, 5, 16), true, ['Shabbat Machar Chodesh'], s),
      (DateTime(2026, 5, 22), true, ['Shavuot I'], f),
      (DateTime(2026, 7, 4), true, ['Pinchas occurring after 17 Tammuz'], s),
      (DateTime(2026, 7, 23), true, ["Tish'a B'Av"], null),
      (DateTime(2026, 9, 5), true, ['Nitzavim-Vayeilech'], s),
      (DateTime(2026, 9, 12), true, ['Rosh Hashana I'], HaftaraBlessing.roshHashana),
      (DateTime(2026, 9, 19), true, ["Shabbat Shuva (with Ha'azinu)"], s),
      (DateTime(2026, 9, 21), true, ['Yom Kippur', 'Yom Kippur (Mincha, Traditional)'], HaftaraBlessing.yomKippur),
      (DateTime(2026, 10, 3), true, ['Simchat Torah'], f),
      (DateTime(2026, 12, 5), true, ['Chanukah (on Shabbat)'], s),
      (DateTime(2026, 12, 12), true, ['Chanukah Day 8 (on Shabbat)'], s),
      (DateTime(2028, 10, 7), true, ['Sukkot Shabbat Chol ha-Moed'], f),
      (DateTime(2029, 8, 25), true, ['Ki Teitzei with 3rd Haftarah of Consolation'], s),
      (DateTime(2029, 9, 15), true, ['Shabbat Shuva (with Vayeilech)'], s),
      // The diaspora's second days.
      (DateTime(2026, 4, 3), false, ['Pesach II'], f),
      (DateTime(2026, 4, 9), false, ['Pesach VIII'], f),
      (DateTime(2026, 5, 23), false, ['Shavuot II'], f),
      (DateTime(2026, 6, 27), false, ['Chukat-Balak'], s),
      (DateTime(2026, 10, 3), false, ['Shmini Atzeret'], f),
    ];
    for (final (date, inIsrael, names, blessing) in cases) {
      test('${date.toIso8601String().substring(0, 10)} ${inIsrael ? 'Israel' : 'diaspora'}: ${names.first}', () {
        final jc = day(date, inIsrael: inIsrael);
        expect(HaftaraCalculator.getHaftaros(jc), names);
        expect(HaftaraCalculator.getHaftaraBlessing(jc), blessing);
      });
    }
  });

  test('a weekday has none; Tisha B\'Av in Israel and abroad alike', () {
    expect(HaftaraCalculator.getHaftaros(day(DateTime(2026, 11, 25))), isEmpty);
    expect(HaftaraCalculator.getHaftaraBlessing(day(DateTime(2026, 11, 25))), isNull);
    expect(HaftaraCalculator.getHaftaros(day(DateTime(2026, 7, 23), inIsrael: false)), ["Tish'a B'Av"]);
  });

  test('every Shabbos of a year has one haftara, named in occasions', () {
    var date = DateTime(2026, 1, 3);
    for (var i = 0; i < 52; i++, date = date.add(const Duration(days: 7))) {
      for (final inIsrael in [true, false]) {
        final names = HaftaraCalculator.getHaftaros(day(date, inIsrael: inIsrael));
        expect(names, hasLength(1), reason: '$date');
        expect(HaftaraCalculator.occasions, contains(names.single));
      }
    }
  });
}
