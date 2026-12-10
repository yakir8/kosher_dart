# kosher_dart API

A specialized calendar library that calculates astronomical times, including sunrise and sunset, and Jewish _zmanim_ (religious times for prayers and other Jewish religious duties), along with the Jewish calendar, holidays, the haftara of the day and daily learning schedules.
It is a Dart port of the [KosherJava Zmanim API](https://github.com/KosherJava/zmanim).

## License

The library is released under the LGPL 2.1 license.

`HaftaraCalculator`, `DailyRambamCalculator` and `DailyMusarCalculator` follow the rules and schedules of
[hebcal-leyning](https://github.com/hebcal/hebcal-leyning) and [hebcal-learning](https://github.com/hebcal/hebcal-learning),
released under the BSD 2-Clause license; their notice is kept in those source files.

## Getting Started

Add this to your package's pubspec.yaml file:
``` pubspec.yaml
dependencies:
  kosher_dart: ^2.2.0
```

## Usage
#### Import the package
To use this plugin, follow the plugin [installation instructions](https://pub.dev/packages/kosher_dart/install).
#### Use the plugin
Add the following import to your Dart code:
```
import 'package:kosher_dart/kosher_dart.dart';
```

##### Get Hebrew date
```
  JewishDate jewishDate = JewishDate();
  HebrewDateFormatter hebrewDateFormatter = HebrewDateFormatter();
  hebrewDateFormatter.hebrewFormat = true; // optional
  hebrewDateFormatter.useGershGershayim = true; // optional
  String hebrewDate = hebrewDateFormatter.format(jewishDate);
```
##### Get jewish holiday
```
  JewishCalendar jewishCalendar = JewishCalendar();
  HebrewDateFormatter hebrewDateFormatter = HebrewDateFormatter();
  
  jewishCalendar.inIsrael = true; // set to true if your location is in israel
  hebrewDateFormatter.hebrewFormat = true; // optional
  hebrewDateFormatter.useGershGershayim = true; // optional
  
  String yomTov = hebrewDateFormatter.formatYomTov(jewishCalendar);
```

##### Get a yahrzeit or a birthday
```
  // 7 Adar 5759, a common year; 5787 is a leap year
  JewishDate death = JewishDate.initDate(
        jewishYear: 5759, jewishMonth: JewishDate.ADAR, jewishDayOfMonth: 7);
  JewishDate? yahrzeit = JewishAnniversary.getYahrzeit(death, 5787); // 7 Adar I (Rema)
  // Sephardi custom: a death in Adar of a common year is remembered in Adar II of a leap year
  JewishDate? sephardi = JewishAnniversary.getYahrzeit(death, 5787, adarIIInLeapYear: true); // 7 Adar II
  JewishDate? birthday = JewishAnniversary.getBirthdayOrAnniversary(death, 5787); // 7 Adar II
```

##### Get the haftara and the daily learning
```
  JewishCalendar jewishCalendar = JewishCalendar()..inIsrael = true;
  List<String> haftaros = HaftaraCalculator.getHaftaros(jewishCalendar); // e.g. ['Shabbat Zachor']
  HaftaraBlessing? blessing = HaftaraCalculator.getHaftaraBlessing(jewishCalendar);
  List<RambamYomiUnit> rambam = DailyRambamCalculator.getDailyRambam(jewishCalendar); // 3 chapters a day
  List<ChofetzChaimReading> chofetzChaim = DailyMusarCalculator.getChofetzChaim(jewishCalendar);
  List<ShemiratHaLashonReading> shemiratHaLashon = DailyMusarCalculator.getShemiratHaLashon(jewishCalendar);
```

##### Get time of the day
```
  GeoLocation geoLocation = GeoLocation.setLocation(
        'Jerusalem', 31.7962419, 35.2453988, DateTime.now());
    ComplexZmanimCalendar complexZmanimCalendar = ComplexZmanimCalendar.intGeoLocation(geoLocation);
    DateTime? sofZmanTfila = complexZmanimCalendar.getSofZmanTfilaGRA();
    DateTime? minchaKetana = complexZmanimCalendar.getMinchaKetana();
```
A zman is `null` when it does not occur that day, for example when the sun does not reach its angle
(alos 16.1° in London in midsummer, sunrise in a polar night), so check for `null` instead of using `!`.

##### Get candle lighting
```
  // Friday and Erev Yom Tov: sunset minus the offset (18 minutes by default);
  // a night that ends Shabbos or Yom Tov: tzais; Chanukah: the time to light; otherwise null
  DateTime? candleLighting = complexZmanimCalendar.getCandleLighting(inIsrael: true);
```