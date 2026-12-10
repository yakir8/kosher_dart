/// Tests for [JewishAnniversary]: the yahrzeit and the birthday of every 1st, 29th and 30th of every month of
/// 5740-5790, in a year of each kind, against hebcal's answers (`test/data/anniversary_hebcal.txt`), and the
/// Sephardi custom for a yahrzeit of _Adar_ in a leap year.
library;

import 'dart:io';

import 'package:kosher_dart/kosher_dart.dart';
import 'package:test/test.dart';

void main() {
  JewishDate date(int year, int month, int day) =>
      JewishDate.initDate(jewishYear: year, jewishMonth: month, jewishDayOfMonth: day);

  String format(JewishDate? d) => d == null ? '-' : '${d.getJewishMonth()}.${d.getJewishDayOfMonth()}';

  group('against hebcal', () {
    final lines = File('test/data/anniversary_hebcal.txt').readAsLinesSync();
    final targets = lines
        .firstWhere((l) => l.startsWith('# targets '))
        .substring('# targets '.length)
        .split(' ')
        .map(int.parse)
        .toList();
    final rows = lines.where((l) => l.isNotEmpty && !l.startsWith('#')).toList();

    test('has every date', () => expect(rows, hasLength(1597)));

    test('yahrzeit and birthday', () {
      for (final row in rows) {
        final [key, yahrzeits, birthdays] = row.split('|');
        final [y, m, d] = key.split(' ').map(int.parse).toList();
        final original = date(y, m, d);
        final yahrzeit = [for (final t in targets) format(JewishAnniversary.getYahrzeit(original, t))].join(' ');
        final birthday = [for (final t in targets) format(JewishAnniversary.getBirthdayOrAnniversary(original, t))]
            .join(' ');
        expect(yahrzeit, yahrzeits, reason: 'yahrzeit of $key');
        expect(birthday, birthdays, reason: 'birthday of $key');
      }
    });
  });

  group('yahrzeit', () {
    test('none in the year of death or before', () {
      expect(JewishAnniversary.getYahrzeit(date(5786, JewishDate.NISSAN, 1), 5786), isNull);
      expect(JewishAnniversary.getYahrzeit(date(5786, JewishDate.NISSAN, 1), 5785), isNull);
    });

    test('Adar of a common year: Adar I by default, Adar II by the Sephardi custom', () {
      // 5783 is a common year, 5787 a leap year.
      final death = date(5783, JewishDate.ADAR, 14);
      expect(format(JewishAnniversary.getYahrzeit(death, 5787)), '12.14');
      expect(format(JewishAnniversary.getYahrzeit(death, 5787, adarIIInLeapYear: true)), '13.14');
      // A common year has one Adar either way.
      expect(format(JewishAnniversary.getYahrzeit(death, 5786, adarIIInLeapYear: true)), '12.14');
    });

    test('Adar I of a leap year stays Adar I, whatever the custom', () {
      final death = date(5784, JewishDate.ADAR, 14);
      expect(format(JewishAnniversary.getYahrzeit(death, 5787, adarIIInLeapYear: true)), '12.14');
    });

    test('the documented example', () {
      final death = date(5774, JewishDate.ADAR, 30);
      expect(format(JewishAnniversary.getYahrzeit(death, 5780)), '11.30');
      expect(format(JewishAnniversary.getYahrzeit(death, 5784)), '12.30');
    });
  });

  group('birthday', () {
    test('the year itself is the date; before it none', () {
      expect(format(JewishAnniversary.getBirthdayOrAnniversary(date(5786, JewishDate.TISHREI, 5), 5786)), '7.5');
      expect(JewishAnniversary.getBirthdayOrAnniversary(date(5786, JewishDate.TISHREI, 5), 5785), isNull);
    });

    test('the documented example', () {
      expect(format(JewishAnniversary.getBirthdayOrAnniversary(date(5774, JewishDate.ADAR, 30), 5780)), '1.1');
    });
  });
}
