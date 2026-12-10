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
 * The rules and the occasion names are those of hebcal-leyning (specialReadings.ts, getLeyningKeyForEvent.ts and
 * holiday-readings.json), distributed under the following license:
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
import 'package:kosher_dart/src/hebrewcalendar/jewish_date.dart';

/// The blessing said after the _haftara_, which closes differently by the day.
enum HaftaraBlessing {
  /// Shabbos, and Shabbos Chol Hamoed Pesach.
  shabbos,

  /// The festivals (_Yom Tov_), and Shabbos Chol Hamoed Succos.
  festival,

  /// Rosh Hashana.
  roshHashana,

  /// Yom Kippur.
  yomKippur,
}

/// Calculates which _haftara_ is read on a day: the weekly _parsha_'s, or that of a special Shabbos, a _Yom Tov_,
/// Tisha B'Av or Yom Kippur (with its Mincha). The Ashkenazi and Sephardi haftaros differ in their text, not in the
/// occasion, so one occasion name serves both.
///
/// The rules and the names are those of [hebcal-leyning](https://github.com/hebcal/hebcal-leyning) (BSD 2-Clause,
/// © hebcal), so a haftara is named as hebcal names it ([occasions]), and the results were checked against hebcal's
/// published readings for 2026 to 2033, in Israel and the diaspora. Set [JewishCalendar.inIsrael] before calling.
///
/// Usage:
/// ```dart
/// final jc = JewishCalendar.fromDateTime(DateTime(2026, 2, 28))..inIsrael = true;
/// HaftaraCalculator.getHaftaros(jc); // ['Shabbat Zachor']
/// HaftaraCalculator.getHaftaraBlessing(jc); // HaftaraBlessing.shabbos
/// ```
class HaftaraCalculator {
  HaftaraCalculator._();

  /// The weekly _parshiyos_ in the order of [Parsha] (BERESHIS ... VZOS_HABERACHA, then the joined ones), as hebcal
  /// names them. A joined parsha has the second one's haftara, Achrei Mot-Kedoshim its own.
  static const List<String> parshiyos = [
    'Bereshit', 'Noach', 'Lech-Lecha', 'Vayera', 'Chayei Sara', 'Toldot', 'Vayetzei', 'Vayishlach',
    'Vayeshev', 'Miketz', 'Vayigash', 'Vayechi', 'Shemot', 'Vaera', 'Bo', 'Beshalach', 'Yitro',
    'Mishpatim', 'Terumah', 'Tetzaveh', 'Ki Tisa', 'Vayakhel', 'Pekudei', 'Vayikra', 'Tzav', 'Shmini',
    'Tazria', 'Metzora', 'Achrei Mot', 'Kedoshim', 'Emor', 'Behar', 'Bechukotai', 'Bamidbar', 'Nasso',
    "Beha'alotcha", "Sh'lach", 'Korach', 'Chukat', 'Balak', 'Pinchas', 'Matot', 'Masei', 'Devarim',
    'Vaetchanan', 'Eikev', "Re'eh", 'Shoftim', 'Ki Teitzei', 'Ki Tavo', 'Nitzavim', 'Vayeilech',
    "Ha'azinu", 'Vezot Haberakhah',
    'Vayakhel-Pekudei', 'Tazria-Metzora', 'Achrei Mot-Kedoshim', 'Behar-Bechukotai', 'Chukat-Balak',
    'Matot-Masei', 'Nitzavim-Vayeilech',
  ];

  /// Every other day with a haftara of its own, as hebcal names it.
  static const List<String> specials = [
    'Shabbat Shekalim', 'Shabbat Zachor', 'Shabbat Parah', 'Shabbat HaChodesh', 'Shabbat HaGadol',
    'Shabbat Shuva (with Vayeilech)', "Shabbat Shuva (with Ha'azinu)",
    'Shabbat Rosh Chodesh', 'Shabbat Machar Chodesh', 'Shabbat Rosh Chodesh Chanukah',
    'Chanukah (on Shabbat)', 'Chanukah Day 8 (on Shabbat)',
    'Pinchas occurring after 17 Tammuz', 'Masei on Shabbat Rosh Chodesh',
    'Ki Teitzei with 3rd Haftarah of Consolation', 'Kedoshim following Special Shabbat',
    'Rosh Hashana I', 'Rosh Hashana II', 'Yom Kippur', 'Yom Kippur (Mincha, Traditional)',
    'Sukkot I', 'Sukkot II', 'Sukkot Shabbat Chol ha-Moed', 'Shmini Atzeret', 'Simchat Torah',
    'Pesach I', 'Pesach II', 'Pesach Shabbat Chol ha-Moed', 'Pesach VII', 'Pesach VIII',
    'Shavuot I', 'Shavuot II', "Tish'a B'Av",
  ];

  /// Every name [getHaftaros] can return.
  static const List<String> occasions = [...parshiyos, ...specials];

  /// Returns the haftaros read on [jewishCalendar]: the morning's and, on Yom Kippur, Mincha's as well. Returns an
  /// empty list on a day without a haftara.
  ///
  /// - [jewishCalendar]: the day, with [JewishCalendar.inIsrael] set (the diaspora has a second day of _Yom Tov_).
  ///
  /// Returns the names of the day's haftaros, from [occasions].
  static List<String> getHaftaros(JewishCalendar jewishCalendar) {
    final jc = jewishCalendar;
    final inIsrael = jc.inIsrael;
    final month = jc.getJewishMonth();
    final day = jc.getJewishDayOfMonth();
    final shabbos = jc.getDayOfWeek() == JewishDate.saturday;

    if (jc.getYomTovIndex() == JewishCalendar.TISHA_BEAV) return const ["Tish'a B'Av"];
    switch (month) {
      case JewishDate.NISSAN:
        if (day == 15) return const ['Pesach I'];
        if (day == 16 && !inIsrael) return const ['Pesach II'];
        if (day >= 16 && day <= 20 && shabbos) return const ['Pesach Shabbat Chol ha-Moed'];
        if (day == 21) return const ['Pesach VII'];
        if (day == 22 && !inIsrael) return const ['Pesach VIII'];
      case JewishDate.SIVAN:
        if (day == 6) return const ['Shavuot I'];
        if (day == 7 && !inIsrael) return const ['Shavuot II'];
      case JewishDate.TISHREI:
        if (day == 1) return const ['Rosh Hashana I'];
        if (day == 2) return const ['Rosh Hashana II'];
        if (day == 10) return const ['Yom Kippur', 'Yom Kippur (Mincha, Traditional)'];
        if (day == 15) return const ['Sukkot I'];
        if (day == 16 && !inIsrael) return const ['Sukkot II'];
        if (day >= 16 && day <= 21 && shabbos) return const ['Sukkot Shabbat Chol ha-Moed'];
        if (day == 22) return [inIsrael ? 'Simchat Torah' : 'Shmini Atzeret'];
        if (day == 23 && !inIsrael) return const ['Simchat Torah'];
    }
    if (!shabbos) return const [];

    // Shabbos: the special ones first (hebcal's handleSpecial: the first haftara found).
    if (month == JewishDate.TISHREI && day >= 3 && day <= 9) {
      return [
        jc.getParshah() == Parsha.HAAZINU ? "Shabbat Shuva (with Ha'azinu)" : 'Shabbat Shuva (with Vayeilech)',
      ];
    }
    if (jc.isChanukah()) {
      if (day == 30 || day == 1) return const ['Shabbat Rosh Chodesh Chanukah'];
      return [jc.getDayOfChanukah() == 8 ? 'Chanukah Day 8 (on Shabbat)' : 'Chanukah (on Shabbat)'];
    }
    switch (jc.getSpecialShabbos()) {
      case Parsha.SHKALIM:
        return const ['Shabbat Shekalim'];
      case Parsha.ZACHOR:
        return const ['Shabbat Zachor'];
      case Parsha.PARA:
        return const ['Shabbat Parah'];
      case Parsha.HACHODESH:
        return const ['Shabbat HaChodesh'];
      default:
    }
    if (month == JewishDate.NISSAN && day >= 8 && day <= 14) return const ['Shabbat HaGadol'];

    final parsha = jc.getParshah();
    if (parsha == Parsha.NONE || parsha.index > parshiyos.length) return const [];
    final name = parshiyos[parsha.index - 1];
    if (name == 'Pinchas' && day > 17) return const ['Pinchas occurring after 17 Tammuz'];
    if (day == 30 || day == 1) {
      // Matot-Masei has no Rosh Chodesh haftara of its own then; Masei alone has.
      if (name == 'Masei') return const ['Masei on Shabbat Rosh Chodesh'];
      if (name == 'Matot-Masei') return const ['Matot-Masei'];
      return const ['Shabbat Rosh Chodesh'];
    }
    if (name == 'Ki Teitzei' && day == 14) return const ['Ki Teitzei with 3rd Haftarah of Consolation'];
    if (name == 'Kedoshim' &&
        ((month == JewishDate.NISSAN && (day == 26 || day == 28)) || (month == JewishDate.IYAR && day == 6))) {
      return const ['Kedoshim following Special Shabbat'];
    }
    if (month != JewishDate.AV) {
      final tomorrow = (jc.clone()..forward(Calendar.DATE, 1)).getJewishDayOfMonth();
      if (tomorrow == 30 || tomorrow == 1) return const ['Shabbat Machar Chodesh'];
    }
    return [name];
  }

  /// Returns the closing blessing of the haftara read on [jewishCalendar], or null on Tisha B'Av (which has none)
  /// and on a day without a haftara. Shabbos Chol Hamoed Pesach has Shabbos's, Shabbos Chol Hamoed Succos the
  /// festival's.
  ///
  /// - [jewishCalendar]: the day, with [JewishCalendar.inIsrael] set.
  ///
  /// Returns the blessing, or null.
  static HaftaraBlessing? getHaftaraBlessing(JewishCalendar jewishCalendar) {
    final names = getHaftaros(jewishCalendar);
    if (names.isEmpty || names.first == "Tish'a B'Av") return null;
    final first = names.first;
    if (first.startsWith('Rosh Hashana')) return HaftaraBlessing.roshHashana;
    if (first.startsWith('Yom Kippur')) return HaftaraBlessing.yomKippur;
    if (first == 'Sukkot Shabbat Chol ha-Moed' || jewishCalendar.isYomTovAssurBemelacha()) {
      return HaftaraBlessing.festival;
    }
    return HaftaraBlessing.shabbos;
  }
}
