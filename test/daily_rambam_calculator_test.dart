/// Tests for [DailyRambamCalculator]: the cycles' length and exceptions, and days checked against chabad.org's and
/// hebcal's published Daily Rambam.
library;

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  List<RambamYomiUnit> on(int y, int m, int d, {int chapters = 3}) =>
      DailyRambamCalculator.getDailyRambam(JewishCalendar.fromDateTime(DateTime(y, m, d)), chaptersPerDay: chapters);

  String name(RambamYomiUnit u) => DailyRambamCalculator.hilchos[u.hilchos!].name;

  test('both cycles cover the introduction and 1005 chapters in 1017 places', () {
    expect(DailyRambamCalculator.threeChapterUnits, hasLength(1017));
    expect(DailyRambamCalculator.oneChapterUnits, hasLength(1017));
    expect(DailyRambamCalculator.hilchos.fold<int>(0, (n, h) => n + h.chapters), 1005);
    expect(DailyRambamCalculator.threeChapterCycleDays * 3, 1017);
  });

  test('the 1-chapter cycle: Seder HaTefila 4-5 in one day, the Haggadah after Chametz uMatzah', () {
    final units = DailyRambamCalculator.oneChapterUnits;
    expect(units.where((u) => u.chapters.length == 2).single.chapters, [4, 5]);
    final haggadah = units.indexWhere((u) => u.hilchos == null && u.haggadah);
    expect(name(units[haggadah - 1]), 'הלכות חמץ ומצה');
    expect(units[haggadah - 1].chapters, [8]);
  });

  test('the 3-chapter cycle reads the Haggadah with Chametz uMatzah 8', () {
    final withHaggadah = DailyRambamCalculator.threeChapterUnits.where((u) => u.haggadah).single;
    expect(name(withHaggadah), 'הלכות חמץ ומצה');
    expect(withHaggadah.chapters, [8]);
  });

  test('days of the 3-chapter cycle', () {
    final day = on(2026, 11, 25);
    expect(day.map(name).toSet(), {'הלכות מלווה ולווה'});
    expect(day.expand((u) => u.chapters), [4, 5, 6]);
    expect(on(2027, 1, 8).map((u) => u.introduction), [1, 2, 3]);
    expect(on(2027, 1, 11).map((u) => u.introduction), [10, 11, 12]);
    expect(on(2027, 1, 12).map(name).toSet(), {'הלכות יסודי התורה'});
    expect(on(1984, 4, 29).map((u) => u.introduction), [1, 2, 3]);
  });

  test('a day of the 1-chapter cycle', () {
    final day = on(2026, 11, 25, chapters: 1).single;
    expect(name(day), 'הלכות מאכלות אסורות');
    expect(day.chapters, [15]);
  });

  test('before the start, or another number of chapters, throws', () {
    expect(() => on(1984, 4, 28), throwsArgumentError);
    expect(() => on(2026, 11, 25, chapters: 2), throwsArgumentError);
  });
}
