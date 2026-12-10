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
 */

import 'package:kosher_dart/src/hebrewcalendar/jewish_date.dart';

/// Calculates the yearly anniversary of a Hebrew date in a given Jewish year: a _yahrzeit_ (the anniversary of a
/// death) with [getYahrzeit], and a birthday or any other anniversary with [getBirthdayOrAnniversary].
///
/// Most dates simply fall on the same day and month every year. The exceptions are the days a year may lack:
/// the 30th of _Cheshvan_ and _Kislev_, whose length changes from year to year, and _Adar_, which is doubled in a
/// leap year. The rules follow the customary practice as set out by Edward M. Reingold and Nachum Dershowitz,
/// _Calendrical Calculations_ (the yahrzeit, p. 113, and the birthday, p. 111), and the _Shulchan Aruch_, Orach
/// Chaim 568:7 with the _Rema_ for a yahrzeit of _Adar_ in a leap year.
///
/// Neither method knows the time of day: a death or birth after sunset belongs to the next Hebrew date, which the
/// caller passes in.
///
/// Usage:
/// ```dart
/// final death = JewishDate.initDate(jewishYear: 5759, jewishMonth: JewishDate.TEVES, jewishDayOfMonth: 2);
/// final yahrzeit = JewishAnniversary.getYahrzeit(death, 5787); // 2 Teves 5787
/// ```
class JewishAnniversary {
  JewishAnniversary._();

  /// Returns the _yahrzeit_ in [jewishYear] of a death on [dateOfDeath], or null when [jewishYear] is not after
  /// the year of death.
  ///
  /// - The 30th of _Cheshvan_ or _Kislev_: the first anniversary decides. If the year after the death had no 30th
  ///   in that month, the yahrzeit is always the month's last day (the 29th, or the 30th when the year has one).
  ///   Otherwise it is the 30th, moved to the 1st of the next month in a year without one.
  /// - _Adar II_ of a leap year: the same day of the year's last _Adar_ (_Adar_ in a common year, _Adar II_ in a
  ///   leap year).
  /// - _Adar_ of a common year, in a leap year: _Adar I_ by default, as the _Rema_ rules (Orach Chaim 568:7) and
  ///   as _Calendrical Calculations_ gives; _Adar II_ when [adarIIInLeapYear] is true, as the _Shulchan Aruch_
  ///   rules there (the Sephardi custom).
  /// - The 30th of _Adar I_, in a common year (whose _Adar_ has 29 days): the 30th of _Shevat_.
  /// - Any other date: the same day and month.
  ///
  /// - [dateOfDeath]: the Hebrew date of death (the next date when the death was after sunset).
  /// - [jewishYear]: the Jewish year of the anniversary.
  /// - [adarIIInLeapYear]: whether a death in _Adar_ of a common year is remembered in _Adar II_ of a leap year.
  ///
  /// Returns the date of the yahrzeit, or null.
  ///
  /// Example: a death on 30 _Adar I_ 5774 has its yahrzeit on 30 _Shevat_ 5780 and on 30 _Adar I_ 5784.
  static JewishDate? getYahrzeit(JewishDate dateOfDeath, int jewishYear, {bool adarIIInLeapYear = false}) {
    final year = dateOfDeath.getJewishYear();
    if (jewishYear <= year) return null;
    var month = dateOfDeath.getJewishMonth();
    var day = dateOfDeath.getJewishDayOfMonth();

    if (day == 30 && (month == JewishDate.CHESHVAN || month == JewishDate.KISLEV)) {
      final firstAnniversaryHadThirtieth = _hasThirtieth(month, year + 1);
      final hasThirtieth = _hasThirtieth(month, jewishYear);
      if (!firstAnniversaryHadThirtieth) {
        day = hasThirtieth ? 30 : 29;
      } else if (!hasThirtieth) {
        month = month == JewishDate.CHESHVAN ? JewishDate.KISLEV : JewishDate.TEVES;
        day = 1;
      }
    } else if (month == JewishDate.ADAR_II) {
      month = _lastMonth(jewishYear);
    } else if (month == JewishDate.ADAR && !_isLeapYear(year)) {
      if (adarIIInLeapYear) month = _lastMonth(jewishYear);
    } else if (month == JewishDate.ADAR && day == 30 && !_isLeapYear(jewishYear)) {
      month = JewishDate.SHEVAT;
    }
    return JewishDate.initDate(jewishYear: jewishYear, jewishMonth: month, jewishDayOfMonth: day);
  }

  /// Returns the birthday, or any other yearly anniversary that is not a _yahrzeit_, in [jewishYear] of [date], or
  /// null when [jewishYear] is before the year of [date] (in that year itself it is [date]).
  ///
  /// - _Adar_ of a common year or _Adar II_ of a leap year: the same day of the year's last _Adar_ (_Adar II_ in a
  ///   leap year), so a boy born in _Adar_ of a common year becomes bar mitzvah in _Adar II_.
  /// - The 30th of _Cheshvan_, _Kislev_ or _Adar I_: the 1st of the next month in a year without it.
  /// - The first 29 days of _Adar I_: the same day of _Adar_ in a common year.
  /// - Any other date: the same day and month.
  ///
  /// - [date]: the Hebrew date of the birth or the event (the next date when it was after sunset).
  /// - [jewishYear]: the Jewish year of the anniversary.
  ///
  /// Returns the date of the anniversary, or null.
  ///
  /// Example: a birth on 30 _Adar I_ 5774 has its birthday on 1 _Nissan_ 5780.
  static JewishDate? getBirthdayOrAnniversary(JewishDate date, int jewishYear) {
    final year = date.getJewishYear();
    if (jewishYear < year) return null;
    var month = date.getJewishMonth();
    var day = date.getJewishDayOfMonth();

    if (jewishYear > year) {
      if (month == JewishDate.ADAR_II || (month == JewishDate.ADAR && !_isLeapYear(year))) {
        month = _lastMonth(jewishYear);
      } else if (day == 30 && (month == JewishDate.CHESHVAN || month == JewishDate.KISLEV)) {
        if (!_hasThirtieth(month, jewishYear)) {
          month = month == JewishDate.CHESHVAN ? JewishDate.KISLEV : JewishDate.TEVES;
          day = 1;
        }
      } else if (month == JewishDate.ADAR && day == 30 && !_isLeapYear(jewishYear)) {
        month = JewishDate.NISSAN;
        day = 1;
      }
    }
    return JewishDate.initDate(jewishYear: jewishYear, jewishMonth: month, jewishDayOfMonth: day);
  }

  /// The first day of [year], for its year-wide properties.
  static JewishDate _yearOf(int year) =>
      JewishDate.initDate(jewishYear: year, jewishMonth: JewishDate.TISHREI, jewishDayOfMonth: 1);

  static bool _isLeapYear(int year) => _yearOf(year).isJewishLeapYear();

  /// _Adar_ in a common year, _Adar II_ in a leap year.
  static int _lastMonth(int year) => _isLeapYear(year) ? JewishDate.ADAR_II : JewishDate.ADAR;

  /// Whether [month] (_Cheshvan_ or _Kislev_) has a 30th day in [year].
  static bool _hasThirtieth(int month, int year) {
    final first = _yearOf(year);
    return month == JewishDate.CHESHVAN ? first.isCheshvanLong() : !first.isKislevShort();
  }
}
