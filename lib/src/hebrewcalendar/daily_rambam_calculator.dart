/*
 * Zmanim Dart API
 *
 * Copyright (C) 2026 Yakir Benin
 *
 * This library is free software; you can redistribute it and/or modify it under the terms of the GNU Lesser General
 * License as published by the Free Software Foundation; either version 2.1 of the License, or (at your option)
 * any later version.
 *
 * This library is distributed in the hope that it will be useful,but WITHOUT ANY WARRANTY; without even the implied
 * warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU Lesser General License for more
 * details.
 * You should have received a copy of the GNU Lesser General License along with this library; if not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA,
 * or connect to: http://www.gnu.org/licenses/old-licenses/lgpl-2.1.html
 *
 * The cycles' start, length and exceptions are those of hebcal-learning (rambam1Base.ts and rambam3Base.ts),
 * distributed under the following license:
 *
 * BSD 2-Clause License
 *
 * Copyright (c) 2026, hebcal
 *
 * Redistribution and use in source and binary forms, with or without modification, are permitted provided that the
 * following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice, this list of conditions and the
 *    following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the
 *    following disclaimer in the documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES,
 * INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 * DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
 * SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
 * WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

import 'package:kosher_dart/src/hebrewcalendar/jewish_calendar.dart';

/// One set of _hilchos_ of the _Mishneh Torah_: its book (_sefer_), its name and its number of chapters, in Hebrew.
class RambamHilchos {
  const RambamHilchos(this.sefer, this.name, this.chapters);

  /// The book, such as `ספר המדע`.
  final String sefer;

  /// The hilchos, such as `הלכות יסודי התורה`.
  final String name;

  /// The number of chapters.
  final int chapters;
}

/// One place in the Daily Rambam: chapters of a [RambamHilchos], a part of the Rambam's introduction, or the
/// _Haggadah_ he wrote after _Hilchos Chametz uMatzah_.
class RambamYomiUnit {
  const RambamYomiUnit._({this.hilchos, this.chapters = const [], this.introduction, this.haggadah = false});

  /// The index of the hilchos in [DailyRambamCalculator.hilchos], or null for the introduction and the Haggadah.
  final int? hilchos;

  /// The chapters learnt, 1-based: one, or two in the 1-chapter cycle's day of _Seder HaTefila_ 4-5.
  final List<int> chapters;

  /// The part of the introduction, 1-12, or null: 1-3 the transmission of the Oral Law, 4-6 the positive mitzvos,
  /// 7-9 the negative mitzvos, 10-12 the division of the books.
  final int? introduction;

  /// Whether the _Haggadah_ is learnt: alone (the 1-chapter cycle's day after _Chametz uMatzah_), or with the last
  /// chapter of _Chametz uMatzah_ (the 3-chapter cycle).
  final bool haggadah;

  @override
  bool operator ==(Object other) =>
      other is RambamYomiUnit &&
      other.hilchos == hilchos &&
      other.introduction == introduction &&
      other.haggadah == haggadah &&
      other.chapters.length == chapters.length &&
      Iterable.generate(chapters.length).every((i) => other.chapters[i] == chapters[i]);

  @override
  int get hashCode => Object.hash(hilchos, introduction, haggadah, Object.hashAll(chapters));

  @override
  String toString() => hilchos != null
      ? '${DailyRambamCalculator.hilchos[hilchos!].name} ${chapters.join('-')}${haggadah ? ' + Haggadah' : ''}'
      : introduction != null
          ? 'Introduction $introduction'
          : 'Haggadah';
}

/// Calculates the Daily Rambam (_Rambam Yomi_) set in 1984 (27 Nissan 5744): three chapters a day, finishing the
/// _Mishneh Torah_ in 339 days, or one chapter a day, finishing it in 1017 days, as chabad.org and hebcal publish
/// it. Both cycles start with the introduction, read in 12 parts. The 1-chapter cycle reads _Seder HaTefila_
/// 4-5 in one day and the Haggadah on a day of its own after _Hilchos Chametz uMatzah_; the 3-chapter cycle reads
/// the Haggadah with that hilchos' last chapter.
///
/// The start, the cycles and their exceptions are those of
/// [hebcal-learning](https://github.com/hebcal/hebcal-learning) (BSD 2-Clause, © hebcal).
///
/// Usage:
/// ```dart
/// final jc = JewishCalendar.fromDateTime(DateTime(2026, 11, 25));
/// DailyRambamCalculator.getDailyRambam(jc); // הלכות מלווה ולווה 4, 5 and 6
/// ```
class DailyRambamCalculator {
  DailyRambamCalculator._();

  /// The first day of both cycles: 29 April 1984 (27 Nissan 5744).
  static final DateTime startDate = DateTime.utc(1984, 4, 29);

  /// The days of the 1-chapter cycle.
  static const int oneChapterCycleDays = 1017;

  /// The days of the 3-chapter cycle.
  static const int threeChapterCycleDays = 339;

  /// The _Mishneh Torah_'s hilchos, in order.
  static const List<RambamHilchos> hilchos = [
    RambamHilchos('ספר המדע', 'הלכות יסודי התורה', 10),
    RambamHilchos('ספר המדע', 'הלכות דעות', 7),
    RambamHilchos('ספר המדע', 'הלכות תלמוד תורה', 7),
    RambamHilchos('ספר המדע', 'הלכות עבודה זרה וחוקות הגויים', 12),
    RambamHilchos('ספר המדע', 'הלכות תשובה', 10),
    RambamHilchos('ספר אהבה', 'הלכות קריאת שמע', 4),
    RambamHilchos('ספר אהבה', 'הלכות תפילה וברכת כהנים', 15),
    RambamHilchos('ספר אהבה', 'הלכות תפילין ומזוזה וספר תורה', 10),
    RambamHilchos('ספר אהבה', 'הלכות ציצית', 3),
    RambamHilchos('ספר אהבה', 'הלכות ברכות', 11),
    RambamHilchos('ספר אהבה', 'הלכות מילה', 3),
    RambamHilchos('ספר אהבה', 'סדר התפילה', 5),
    RambamHilchos('ספר זמנים', 'הלכות שבת', 30),
    RambamHilchos('ספר זמנים', 'הלכות עירובין', 8),
    RambamHilchos('ספר זמנים', 'הלכות שביתת עשור', 3),
    RambamHilchos('ספר זמנים', 'הלכות שביתת יום טוב', 8),
    RambamHilchos('ספר זמנים', 'הלכות חמץ ומצה', 8),
    RambamHilchos('ספר זמנים', 'הלכות שופר וסוכה ולולב', 8),
    RambamHilchos('ספר זמנים', 'הלכות שקלים', 4),
    RambamHilchos('ספר זמנים', 'הלכות קידוש החודש', 19),
    RambamHilchos('ספר זמנים', 'הלכות תעניות', 5),
    RambamHilchos('ספר זמנים', 'הלכות מגילה וחנוכה', 4),
    RambamHilchos('ספר נשים', 'הלכות אישות', 25),
    RambamHilchos('ספר נשים', 'הלכות גירושין', 13),
    RambamHilchos('ספר נשים', 'הלכות יבום וחליצה', 8),
    RambamHilchos('ספר נשים', 'הלכות נערה בתולה', 3),
    RambamHilchos('ספר נשים', 'הלכות סוטה', 4),
    RambamHilchos('ספר קדושה', 'הלכות איסורי ביאה', 22),
    RambamHilchos('ספר קדושה', 'הלכות מאכלות אסורות', 17),
    RambamHilchos('ספר קדושה', 'הלכות שחיטה', 14),
    RambamHilchos('ספר הפלאה', 'הלכות שבועות', 12),
    RambamHilchos('ספר הפלאה', 'הלכות נדרים', 13),
    RambamHilchos('ספר הפלאה', 'הלכות נזירות', 10),
    RambamHilchos('ספר הפלאה', 'הלכות ערכים וחרמין', 8),
    RambamHilchos('ספר זרעים', 'הלכות כלאים', 10),
    RambamHilchos('ספר זרעים', 'הלכות מתנות עניים', 10),
    RambamHilchos('ספר זרעים', 'הלכות תרומות', 15),
    RambamHilchos('ספר זרעים', 'הלכות מעשרות', 14),
    RambamHilchos('ספר זרעים', 'הלכות מעשר שני ונטע רבעי', 11),
    RambamHilchos('ספר זרעים', 'הלכות ביכורים ושאר מתנות כהונה שבגבולין', 12),
    RambamHilchos('ספר זרעים', 'הלכות שמיטה ויובל', 13),
    RambamHilchos('ספר עבודה', 'הלכות בית הבחירה', 8),
    RambamHilchos('ספר עבודה', 'הלכות כלי המקדש והעובדין בו', 10),
    RambamHilchos('ספר עבודה', 'הלכות ביאת מקדש', 9),
    RambamHilchos('ספר עבודה', 'הלכות איסורי המזבח', 7),
    RambamHilchos('ספר עבודה', 'הלכות מעשה הקרבנות', 19),
    RambamHilchos('ספר עבודה', 'הלכות תמידים ומוספין', 10),
    RambamHilchos('ספר עבודה', 'הלכות פסולי המוקדשין', 19),
    RambamHilchos('ספר עבודה', 'הלכות עבודת יום הכפורים', 5),
    RambamHilchos('ספר עבודה', 'הלכות מעילה', 8),
    RambamHilchos('ספר קרבנות', 'הלכות קרבן פסח', 10),
    RambamHilchos('ספר קרבנות', 'הלכות חגיגה', 3),
    RambamHilchos('ספר קרבנות', 'הלכות בכורות', 8),
    RambamHilchos('ספר קרבנות', 'הלכות שגגות', 15),
    RambamHilchos('ספר קרבנות', 'הלכות מחוסרי כפרה', 5),
    RambamHilchos('ספר קרבנות', 'הלכות תמורה', 4),
    RambamHilchos('ספר טהרה', 'הלכות טומאת מת', 25),
    RambamHilchos('ספר טהרה', 'הלכות פרה אדומה', 15),
    RambamHilchos('ספר טהרה', 'הלכות טומאת צרעת', 16),
    RambamHilchos('ספר טהרה', 'הלכות מטמאי משכב ומושב', 13),
    RambamHilchos('ספר טהרה', 'הלכות שאר אבות הטומאות', 20),
    RambamHilchos('ספר טהרה', 'הלכות טומאת אוכלים', 16),
    RambamHilchos('ספר טהרה', 'הלכות כלים', 28),
    RambamHilchos('ספר טהרה', 'הלכות מקואות', 11),
    RambamHilchos('ספר נזיקין', 'הלכות נזקי ממון', 14),
    RambamHilchos('ספר נזיקין', 'הלכות גניבה', 9),
    RambamHilchos('ספר נזיקין', 'הלכות גזילה ואבידה', 18),
    RambamHilchos('ספר נזיקין', 'הלכות חובל ומזיק', 8),
    RambamHilchos('ספר נזיקין', 'הלכות רוצח ושמירת נפש', 13),
    RambamHilchos('ספר קנין', 'הלכות מכירה', 30),
    RambamHilchos('ספר קנין', 'הלכות זכייה ומתנה', 12),
    RambamHilchos('ספר קנין', 'הלכות שכנים', 14),
    RambamHilchos('ספר קנין', 'הלכות שלוחין ושותפין', 10),
    RambamHilchos('ספר קנין', 'הלכות עבדים', 9),
    RambamHilchos('ספר משפטים', 'הלכות שכירות', 13),
    RambamHilchos('ספר משפטים', 'הלכות שאלה ופיקדון', 8),
    RambamHilchos('ספר משפטים', 'הלכות מלווה ולווה', 27),
    RambamHilchos('ספר משפטים', 'הלכות טוען ונטען', 16),
    RambamHilchos('ספר משפטים', 'הלכות נחלות', 11),
    RambamHilchos('ספר שופטים', 'הלכות סנהדרין והעונשין המסורין להם', 26),
    RambamHilchos('ספר שופטים', 'הלכות עדות', 22),
    RambamHilchos('ספר שופטים', 'הלכות ממרים', 7),
    RambamHilchos('ספר שופטים', 'הלכות אבל', 14),
    RambamHilchos('ספר שופטים', 'הלכות מלכים ומלחמות', 12),
  ];

  static final int _sederHatefila = hilchos.indexWhere((h) => h.name == 'סדר התפילה');
  static final int _chametzUmatzah = hilchos.indexWhere((h) => h.name == 'הלכות חמץ ומצה');

  static List<RambamYomiUnit> _introduction() =>
      [for (var i = 1; i <= 12; i++) RambamYomiUnit._(introduction: i)];

  /// The 3-chapter cycle's 1017 places, three a day.
  static final List<RambamYomiUnit> threeChapterUnits = List.unmodifiable([
    ..._introduction(),
    for (var h = 0; h < hilchos.length; h++)
      for (var c = 1; c <= hilchos[h].chapters; c++)
        RambamYomiUnit._(
            hilchos: h, chapters: [c], haggadah: h == _chametzUmatzah && c == hilchos[h].chapters),
  ]);

  /// The 1-chapter cycle's 1017 days.
  static final List<RambamYomiUnit> oneChapterUnits = List.unmodifiable([
    ..._introduction(),
    for (var h = 0; h < hilchos.length; h++) ...[
      if (h == _sederHatefila) ...[
        for (var c = 1; c <= 3; c++) RambamYomiUnit._(hilchos: h, chapters: [c]),
        RambamYomiUnit._(hilchos: h, chapters: const [4, 5]),
      ] else
        for (var c = 1; c <= hilchos[h].chapters; c++) RambamYomiUnit._(hilchos: h, chapters: [c]),
      if (h == _chametzUmatzah) const RambamYomiUnit._(haggadah: true),
    ],
  ]);

  /// Returns the Daily Rambam of [jewishCalendar]'s civil date: three places in the 3-chapter cycle, one in the
  /// 1-chapter cycle.
  ///
  /// - [jewishCalendar]: the day. Its Gregorian date is used: the caller decides whether the evening belongs to the
  ///   next day.
  /// - [chaptersPerDay]: 3 (the default) or 1.
  ///
  /// Returns the day's places, in order.
  ///
  /// Throws [ArgumentError] if the date is before [startDate], or [chaptersPerDay] is neither 1 nor 3.
  static List<RambamYomiUnit> getDailyRambam(JewishCalendar jewishCalendar, {int chaptersPerDay = 3}) {
    if (chaptersPerDay != 1 && chaptersPerDay != 3) {
      throw ArgumentError.value(chaptersPerDay, 'chaptersPerDay', 'must be 1 or 3');
    }
    final gregorian = jewishCalendar.getGregorianCalendar();
    final date = DateTime.utc(gregorian.year, gregorian.month, gregorian.day);
    final day = date.difference(startDate).inDays;
    if (day < 0) {
      throw ArgumentError('$date is before the Daily Rambam began on $startDate');
    }
    if (chaptersPerDay == 1) return [oneChapterUnits[day % oneChapterCycleDays]];
    final first = (day % threeChapterCycleDays) * 3;
    return threeChapterUnits.sublist(first, first + 3);
  }
}
