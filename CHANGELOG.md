## 2.2.0
- **Behavior change:** a morning zman now returns null when the sun does not reach its angle that day, as the evening ones always did and as in KosherJava: alos 16.1° in a northern summer (London, early June to early July), misheyakir in Stockholm, sunrise in a polar night, and the zmanim built on them. Before, a made-up time was returned. Code that assumed these are never null (`getAlosHashachar()!`) must handle null (#89)
- **Behavior change:** fixed `ZmanimCalendar.getCandleLighting()` on a night that ends Shabbos or Yom Tov (the second night of Yom Tov, Saturday night before Yom Tov or of Chanukah): it now returns _tzais_ (8.5°) instead of a time before Shabbos or Yom Tov ends. It returns null after the eighth day of Chanukah, gives Erev Chanukah its time, and takes `inIsrael` (default false) for the Israel holiday scheme (#90)
- Added `JewishAnniversary.getYahrzeit()` and `getBirthdayOrAnniversary()`: the anniversary of a Hebrew date in a given year, with the customary rules for the 30th of Cheshvan and Kislev and for Adar in a leap year (`adarIIInLeapYear` for the Sephardi custom of a yahrzeit in Adar II), checked against hebcal for every 1st, 29th and 30th of 5740-5790
- Added `HaftaraCalculator`: the haftara of a day (weekly parsha, special Shabbos, Yom Tov, Tisha B'Av, Yom Kippur with Mincha), in Israel and the diaspora, and its closing blessing (`HaftaraBlessing`), after hebcal-leyning
- Added `DailyRambamCalculator`: the Daily Rambam, 3 chapters or 1 chapter a day, with the introduction and the Haggadah, after hebcal-learning
- Added `DailyMusarCalculator`: the daily Chofetz Chaim and Shemiras HaLashon of the Chofetz Chaim Heritage Foundation's calendars, after hebcal-learning, checked against it for every day of 5786-5792
- Fixed `ZmanimCalendar.isAssurBemlacha()` and the Kiddush Levana and molad methods of `ComplexZmanimCalendar` checking the date a month later, and throwing in December (#91)
- Fixed the documentation of `JewishDate.getGregorianMonth()`: it returns 1-12, as `DateTime.month`
- README: examples for anniversaries, the haftara, daily learning and candle lighting, a note on null zmanim, and credit for the hebcal-leyning and hebcal-learning rules (BSD 2-Clause)

## 2.1.0
- Added `TefilaRules.isAlHanissimRecited()`, `isYaalehVeyavoRecited()` and `isMizmorLesodaRecited()` with the `mizmorLesodaRecitedErevYomKippurAndPesach` setting (Sephardi custom), as in KosherJava
- Added single-holiday checks to `JewishCalendar`, as in KosherJava: `isRoshHashana()`, `isYomKippur()`, `isSuccos()`, `isHoshanaRabba()`, `isShminiAtzeres()`, `isSimchasTorah()`, `isPesach()`, `isShavuos()` and `isTishaBav()`
- Added `JewishCalendar.isMukafChoma` and `JewishCalendar.isPurim()`: Shushan Purim in a city surrounded by a wall, regular Purim elsewhere, as in KosherJava
- Fixed `JewishCalendar.isYomTov()` returning true on _Erev Yom Tov_ (Erev Pesach, Shavuos, Rosh Hashana, Yom Kippur and Succos), as in KosherJava; Hoshana Rabba, 20 Nisan and minor holidays such as Chanukah are still _Yom Tov_ (#67)
- `TefilaRules.isTachanunRecitedShacharis()` checks _Erev Yom Tov_ explicitly instead of relying on the old `isYomTov()` behavior
- Fixed `JewishCalendar.getYomTovIndex()` reporting the 17 Tammuz fast on Shabbos as well as on the postponed Sunday (#71)
- Added Isru Chag with its own holiday index (`ISRU_CHAG` = 36), so it no longer collides with Shushan Purim Katan; `getYomTovIndex()` now returns it, with English and Hebrew names (#69)
- Fixed `ZmanimCalendar.getCandleLighting()` returning _tzais_ instead of a time before sunset on a Friday that is the first day of Yom Tov (#63)
- Fixed the long Omer text (`longOmerFormat`) showing the next day's count, and throwing `RangeError` on day 49 (#75)
- Fixed `HebrewDateFormatter.format(pattern:)`: `yyyy` no longer prints the year twice, time tokens no longer change month names, and `E` returns the day of the week; the pattern is now formatted in a single pass (#74)
- Generic zmanim methods return null when the start or end of the day is missing instead of falling back to sunrise and sunset (for example, MGA 16.1° in London in June no longer returns the GRA time), which also removes an endless recursion when there is no sunrise (#76)
- Fixed `getSolarMidnight()` returning solar noon, and date copies landing on the previous day, when the calendar holds a zoned date such as `TZDateTime` (#77, #86)
- Fixed `ComplexZmanimCalendar.getShabbosExitTime()` skipping a week when today is already Shabbos (#78)
- Fixed the Yerushalmi Daf Yomi calculator: cycle ends, the observed (deferred) Tisha B'Av, time zones, and a page past the end of a tractate (#72)
- `GeoLocation` validates latitude, longitude and elevation, and fixed DMS longitude updates throwing after a western longitude was set (#68)
- Faster `JewishDate` jumps of many days and Gregorian date conversion (#73), and constant lookup lists in `formatHebrewNumber()` (#70)
- Candle lighting tests no longer depend on the machine's time zone (#65)
- Renamed `CLAUDE.md` (its name ended with a space), which broke cloning on Windows (#64)

## 2.0.20
- Improve runtime performance across core calculation functions
- Updated package description to be cleaner and more accurate

## 2.0.19
- Fixed Yom Ha'atzmaut and Yom Hazikaron postponement rules for years when they fall on Friday or Saturday
- Added `JewishDate.back()` support for `Calendar.MONTH` — backward Jewish month rolling with correct Tishrei/Nissan boundary handling
- Overhauled all source file documentation to use effective Dart doc style (`///`) instead of Javadoc (`/** */`), including proper cross-references, Markdown formatting and Dart-idiomatic conventions
- Fixed dangling library doc comments in `JewishDate`, `JewishCalendar` and `HebrewDateFormatter`
- Fixed all `dart analyze` lint warnings: removed unnecessary library name, converted to super parameters, replaced explicit null comparisons with null-aware operators (`?.`)
- Enabled `dangling_library_doc_comments` lint rule in `analysis_options.yaml`
- Added comprehensive unit tests covering Jewish date navigation, leap years, Gregorian month days, Parsha calculation, Yomi calculators and zmanim calendar
- Added GitHub Actions CI workflow to run unit tests on every push and pull request to master

## 2.0.18
- Updated intl dependency constraint from ^0.19.0 to ^0.20.1
- Updated the Dart SDK constraint to >=3.0.0 <4.0.0 to ensure compatibility with newer SDK
- Implemented missing JewishCalendar.initDate constructor body

## 2.0.17
- Update 'intl' to v0.19
- Update Dart SDK
- Fix bug on ZmanimCalendar.getCandleLighting() for erev yom tov sheni out side israel

## 2.0.16
- Bug fix

## 2.0.15
- Fixed syntax mistakes

## 2.0.14
- Replace method 'equals' to operator == on classes AstronomicalCalendar, GeoLocation, JewishCalendar, JewishDate
- Add hashCode() to classes GeoLocation, JewishCalendar, JewishDate
- Added Supporting on Dart 3
- Update 'intl' to v0.18.1

## 2.0.13
- Fix JewishDate.clone()
- Added tefila rules
- 
## 2.0.12
- Fix bug on HebrewDateFormatter.format()

## 2.0.11
- Bug fixed on formatWeeklyParsha();
- Remove  get & set for inIsrael variable.

## 2.0.10
- Fix bug on getShabbosStartTime()
- General syntax fix

## 2.0.9
- Added method isShoavavimWeek()
- Improved implementation of format() method with 'pattern' parameter for building date format
- Changes have been made base on KosherJava (last commit 28.12.2021)
  - Fix AstronomicalCalendar getSunriseSolarDipFromOffset() and getSunsetSolarDipFromOffset (they are still inefficient) to properly allow calculations before and after sun rise/set.
  - Simplify and reduce code duplication in ZmanimCalendar generic zmanim calculations.
  - Added Daf.setMasechtaTransliterated(List<String> masechtosBavliTransliterated) and Daf.setYerushlmiMasechtaTransliterated(List<String> masechtosYerushalmiTransliterated).
  - Added JewishCalendar.isTaanisBechoros().
  - Add seasonal davening based zmanim including Vesein Tal Umatar/ Vesein Berachah / Mashiv Haruach.
  - Fix an issue with sof zman kiddush levana being off by an hour when the molad is on one side of the DST change, and the sof zman on the other.

## 2.0.8
- Fix method getCandleLighting() for Chanukah

## 2.0.7
- Fix method getCandleLighting()

## 2.0.6
- Added method getTallisAndTefillin()
- Added Usage section on README.md file.

## 2.0.5
- Fixed _getSunHourAngleAtSunrise() always return null for same location.

## 2.0.4
- Fixed zmanim calculation on some time zone.

## 2.0.3
- Add support for null safety.
- Fixed Taanis times.

## 2.0.2

- Now only need to import kosher_dart.dart file
- Added method getEventsList() to hebrew_date_formatter.dart file. Return list of events for the day.
- Added method getEvent() to hebrew_date_formatter.dart file. Return event for the day.
- Added method for exit and entry Shabbos time of this week.
- Added method for exit and entry of the closer Yom Tov.
- Added method for exit and entry of the closer Taanis.
- Bugs fixed Based on [KosherJava Zmanim API commit f7e24ce](https://github.com/KosherJava/zmanim/tree/f7e24ce604e3fcd1c10824fc0d18bb7c8a0b7e99)
- Bug & Documentation fix

## 2.0.1

- Bug & Documentation fix.

## 2.0.0

- Added `formatWeeklyParsha` function for getting String of Parsha in given week.
- Bug fix Based on [KosherJava Zmanim API commit cb5977c](https://github.com/KosherJava/zmanim/tree/cb5977c9efa5396660f130eac0150d41b47613d2)

## 1.0.0

Completion of translation from [KosherJava Zmanim API](https://github.com/KosherJava/zmanim) 