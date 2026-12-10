/// Tests for [DailyMusarCalculator]: every day of 5786-5792 against hebcal-learning's readings
/// (`test/data/musar_hebcal.txt`), the 30th's reading on a short month's 29th, and the start dates.
library;

import 'dart:io';

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  JewishDate date(int year, int month, int day) =>
      JewishDate.initDate(jewishYear: year, jewishMonth: month, jewishDayOfMonth: day);

  /// hebcal's names of the sections.
  const ccNames = {
    ChofetzChaimSection.hakdamah: 'Hakdamah',
    ChofetzChaimSection.psichah: 'Psichah',
    ChofetzChaimSection.lavin: 'Lavin',
    ChofetzChaimSection.asin: 'Asin',
    ChofetzChaimSection.arurin: 'Arurin',
    ChofetzChaimSection.hilchosLashonHara: 'HilchosLH',
    ChofetzChaimSection.hilchosRechilus: 'HilchosRechilus',
    ChofetzChaimSection.tziyurim: 'Tziyurim',
  };
  const shNames = {
    ShemiratHaLashonSection.hakdamah: 'Hakdamah',
    ShemiratHaLashonSection.shaarHazechira: 'Shar_Hazechira',
    ShemiratHaLashonSection.shaarHatvuna: 'Shar_Hatvuna',
    ShemiratHaLashonSection.shaarHatorah: 'Shar_Hatorah',
    ShemiratHaLashonSection.chasimasHasefer: 'Chasimas_Hasefer',
    ShemiratHaLashonSection.chapters: 'x',
  };

  String text(String? v) => v == null ? '-' : v.replaceAll(',', '+');

  /// A day's Chofetz Chaim readings joined as hebcal joins them: the first's section and begin; the end of the last,
  /// but after a reading that ends with a list (the preface's), that list's last paragraph.
  String chofetzChaim(List<ChofetzChaimReading> readings) {
    String? end;
    for (final r in readings) {
      end = end != null && end.contains(',') ? end.split(',').last : r.end;
    }
    return '${ccNames[readings.first.section]} ${text(readings.first.begin)} ${text(end)}';
  }

  /// A day's Shemiras HaLashon readings joined as hebcal joins them: the first's book, section and begin, the last's
  /// end (or begin).
  String shemiratHaLashon(List<ShemiratHaLashonReading> readings) {
    final first = readings.first, last = readings.last;
    return '${first.book} ${shNames[first.section]} ${first.begin} ${last.end ?? last.begin}';
  }

  test('every day of 5786-5792 against hebcal', () {
    final rows = File('test/data/musar_hebcal.txt').readAsLinesSync().where((l) => !l.startsWith('#'));
    var days = 0;
    for (final row in rows) {
      final [key, cc, sh] = row.split('|');
      final [y, m, d] = key.split(' ').map(int.parse).toList();
      final day = date(y, m, d);
      expect(chofetzChaim(DailyMusarCalculator.getChofetzChaim(day)), cc, reason: 'Chofetz Chaim $key');
      expect(shemiratHaLashon(DailyMusarCalculator.getShemiratHaLashon(day)), sh, reason: 'Shemiras HaLashon $key');
      days++;
    }
    expect(days, 2540);
  });

  test("a short Cheshvan's 29th reads the 30th's too", () {
    final years = [for (var y = 5786; y < 5800; y++) y];
    final short = years.firstWhere((y) => !date(y, JewishDate.TISHREI, 1).isCheshvanLong());
    final long = years.firstWhere((y) =>
        date(y, JewishDate.TISHREI, 1).isCheshvanLong() &&
        date(y, JewishDate.TISHREI, 1).isJewishLeapYear() == date(short, JewishDate.TISHREI, 1).isJewishLeapYear());
    final shortDay = DailyMusarCalculator.getChofetzChaim(date(short, JewishDate.CHESHVAN, 29));
    final longDay = DailyMusarCalculator.getChofetzChaim(date(long, JewishDate.CHESHVAN, 29));
    final thirtieth = DailyMusarCalculator.getChofetzChaim(date(long, JewishDate.CHESHVAN, 30));
    expect(shortDay.map((r) => '$r'), [...longDay.map((r) => '$r'), ...thirtieth.map((r) => '$r')]);
  });

  test('a reading has Hebrew names and the first and last words where given', () {
    final first = DailyMusarCalculator.getChofetzChaim(date(5787, JewishDate.TISHREI, 1)).single;
    expect(first.section.hebrewName, 'הקדמה');
    expect(first.begin, '1');
    expect(first.end, '4');
    expect(first.textBegin, 'ברוך ד׳');
    final sh = DailyMusarCalculator.getShemiratHaLashon(date(5787, JewishDate.TISHREI, 1)).single;
    expect(sh.book, 1);
    expect(sh.section.hebrewName, 'הקדמה');
  });

  test('before the schedules began, throws', () {
    expect(() => DailyMusarCalculator.getChofetzChaim(date(5633, JewishDate.ELUL, 29)), throwsArgumentError);
    expect(() => DailyMusarCalculator.getShemiratHaLashon(date(5636, JewishDate.SHEVAT, 20)), throwsArgumentError);
  });
}
