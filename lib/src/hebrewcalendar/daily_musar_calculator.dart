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
 * The schedules (daily_musar_schedule.dart) are those of hebcal-learning (chofetzChaimBase.ts and
 * shemiratHaLashonBase.ts), distributed under the following license:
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

import 'package:kosher_dart/src/hebrewcalendar/jewish_date.dart';

part 'daily_musar_schedule.dart';

/// A section of _Sefer Chofetz Chaim_.
enum ChofetzChaimSection {
  /// The preface (_hakdama_), by paragraph.
  hakdamah('הקדמה'),

  /// The opening of the introduction (_pesicha_), by paragraph.
  psichah('פתיחה'),

  /// The negative commandments (_lavin_), by paragraph.
  lavin('לאוין'),

  /// The positive commandments (_asin_), by paragraph.
  asin('עשין'),

  /// The curses (_arurin_), read whole.
  arurin('ארורין'),

  /// Part one, the laws of _lashon hara_, by principle and _seif_ (`'7.10'`: principle 7, seif 10).
  hilchosLashonHara('הלכות לשון הרע'),

  /// Part two, the laws of _rechilus_, by principle and _seif_.
  hilchosRechilus('הלכות רכילות'),

  /// The illustrations (_tziyurim_), by number.
  tziyurim('ציורים');

  const ChofetzChaimSection(this.hebrewName);

  /// The section's name in Hebrew.
  final String hebrewName;
}

/// A section of _Sefer Shemiras HaLashon_.
enum ShemiratHaLashonSection {
  /// Book I's introduction, by paragraph.
  hakdamah('הקדמה'),

  /// Book I, _Shaar HaZechira_, by chapter and paragraph (`'5.3'`).
  shaarHazechira('שער הזכירה'),

  /// Book I, _Shaar HaTevuna_, by chapter and paragraph.
  shaarHatvuna('שער התבונה'),

  /// Book I, _Shaar HaTorah_, by chapter and paragraph.
  shaarHatorah('שער התורה'),

  /// The epilogue (_chasimas hasefer_) of a book, by chapter and paragraph.
  chasimasHasefer('חתימת הספר'),

  /// Book II's chapters, by chapter and paragraph.
  chapters('פרקים');

  const ShemiratHaLashonSection(this.hebrewName);

  /// The section's name in Hebrew.
  final String hebrewName;
}

/// A reading of _Sefer Chofetz Chaim_.
class ChofetzChaimReading {
  const ChofetzChaimReading._(this.section, this.begin, this.end, this.textBegin, this.textEnd);

  /// The section read.
  final ChofetzChaimSection section;

  /// Where the reading begins in [section] (see [ChofetzChaimSection] for the numbering), or null when the whole
  /// section is read.
  final String? begin;

  /// Where the reading ends, or null when it is [begin] alone. The preface's paragraphs as Sefaria lays them out
  /// may give a list: `'33,34'` (paragraph 28, then 33 and 34).
  final String? end;

  /// The first words of the reading, in Hebrew, where the schedule gives them.
  final String? textBegin;

  /// The last words of the reading, in Hebrew, where the schedule gives them.
  final String? textEnd;

  @override
  String toString() => '${section.name} ${begin ?? ''}${end != null ? '-$end' : ''}';
}

/// A reading of _Sefer Shemiras HaLashon_.
class ShemiratHaLashonReading {
  const ShemiratHaLashonReading._(this.book, this.section, this.begin, this.end);

  /// The book: 1 or 2.
  final int book;

  /// The section of [book].
  final ShemiratHaLashonSection section;

  /// Where the reading begins (see [ShemiratHaLashonSection] for the numbering). A footnote is named by its
  /// paragraph: `'19.Footnote_in_11'` is the footnote of chapter 19, paragraph 11.
  final String begin;

  /// Where the reading ends, or null when it is [begin] alone.
  final String? end;

  @override
  String toString() => 'Book $book ${section.name} $begin${end != null ? '-$end' : ''}';
}

class _ChofetzChaimEntry {
  const _ChofetzChaimEntry(this.dates, this.section, this.begin, this.end, this.textBegin, this.textEnd);

  /// Day and month of each of the year's three readings.
  final List<int> dates;
  final ChofetzChaimSection section;
  final String? begin;
  final String? end;
  final String? textBegin;
  final String? textEnd;
}

class _ShemiratHaLashonEntry {
  const _ShemiratHaLashonEntry(
      this.commonDay, this.commonMonth, this.leapDay, this.leapMonth, this.book, this.section, this.begin, this.end);

  final int commonDay;
  final int commonMonth;
  final int leapDay;
  final int leapMonth;
  final int book;
  final ShemiratHaLashonSection section;
  final String begin;
  final String? end;
}

/// Calculates the daily _musar_ of the Chofetz Chaim Heritage Foundation's calendars: _Sefer Chofetz Chaim_, read
/// three times a year, and _Sefer Shemiras HaLashon_, read once a year. Both go by the Hebrew date, so a date has
/// the same reading every year, with one table for a common year and one for a leap year. When _Cheshvan_ or
/// _Kislev_ has no 30th, the 30th's reading is read on the 29th.
///
/// The schedules are those of [hebcal-learning](https://github.com/hebcal/hebcal-learning) (BSD 2-Clause, © hebcal).
/// Where a day has several readings, all are returned in order (hebcal joins them into one).
///
/// Usage:
/// ```dart
/// final jd = JewishDate.initDate(jewishYear: 5787, jewishMonth: JewishDate.TISHREI, jewishDayOfMonth: 1);
/// DailyMusarCalculator.getChofetzChaim(jd); // the preface, paragraphs 1-4
/// DailyMusarCalculator.getShemiratHaLashon(jd); // Book I, the introduction, paragraphs 1-2
/// ```
class DailyMusarCalculator {
  DailyMusarCalculator._();

  /// The first day of the Chofetz Chaim schedule: 1 Tishrei 5634, the year _Sefer Chofetz Chaim_ was published.
  static final JewishDate chofetzChaimStart =
      JewishDate.initDate(jewishYear: 5634, jewishMonth: JewishDate.TISHREI, jewishDayOfMonth: 1);

  /// The first day of the Shemiras HaLashon schedule: 21 Shevat 5636, the day the book was completed.
  static final JewishDate shemiratHaLashonStart =
      JewishDate.initDate(jewishYear: 5636, jewishMonth: JewishDate.SHEVAT, jewishDayOfMonth: 21);

  /// Returns the _Sefer Chofetz Chaim_ readings of [jewishDate].
  ///
  /// - [jewishDate]: the Hebrew date. The caller decides whether the evening belongs to the next day.
  ///
  /// Returns the day's readings, in order; never empty.
  ///
  /// Throws [ArgumentError] if the date is before [chofetzChaimStart].
  static List<ChofetzChaimReading> getChofetzChaim(JewishDate jewishDate) {
    if (jewishDate.compareTo(chofetzChaimStart) < 0) {
      throw ArgumentError('The Chofetz Chaim schedule began on 1 Tishrei 5634');
    }
    final entries = jewishDate.isJewishLeapYear() ? _chofetzChaimLeap : _chofetzChaimCommon;
    return [
      for (final day in _days(jewishDate))
        for (final e in entries)
          if (_isOn(e.dates, day, jewishDate.getJewishMonth()))
            ChofetzChaimReading._(e.section, e.begin, e.end, e.textBegin, e.textEnd),
    ];
  }

  /// Returns the _Sefer Shemiras HaLashon_ readings of [jewishDate].
  ///
  /// - [jewishDate]: the Hebrew date. The caller decides whether the evening belongs to the next day.
  ///
  /// Returns the day's readings, in order; never empty.
  ///
  /// Throws [ArgumentError] if the date is before [shemiratHaLashonStart].
  static List<ShemiratHaLashonReading> getShemiratHaLashon(JewishDate jewishDate) {
    if (jewishDate.compareTo(shemiratHaLashonStart) < 0) {
      throw ArgumentError('The Shemiras HaLashon schedule began on 21 Shevat 5636');
    }
    final leap = jewishDate.isJewishLeapYear();
    final month = jewishDate.getJewishMonth();
    return [
      for (final day in _days(jewishDate))
        for (final e in _shemiratHaLashon)
          if ((leap ? e.leapDay : e.commonDay) == day && (leap ? e.leapMonth : e.commonMonth) == month)
            ShemiratHaLashonReading._(e.book, e.section, e.begin, e.end),
    ];
  }

  /// The days of the month whose readings [jewishDate] reads: its own, and the 30th's on the 29th of a _Cheshvan_
  /// or _Kislev_ without one.
  static List<int> _days(JewishDate jewishDate) {
    final day = jewishDate.getJewishDayOfMonth();
    final month = jewishDate.getJewishMonth();
    final shortMonth = (month == JewishDate.CHESHVAN && !jewishDate.isCheshvanLong()) ||
        (month == JewishDate.KISLEV && jewishDate.isKislevShort());
    return day == 29 && shortMonth ? const [29, 30] : [day];
  }

  static bool _isOn(List<int> dates, int day, int month) {
    for (var i = 0; i < dates.length; i += 2) {
      if (dates[i] == day && dates[i + 1] == month) return true;
    }
    return false;
  }
}
