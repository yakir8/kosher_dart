/// Prints sunrise, sunset and chatzos for a place and a list of UTC dates, so a test can compare them across process
/// time zones. Usage: `print_zmanim.dart latitude longitude yyyy-mm-dd...`
library;

import 'package:kosher_dart/kosher_dart.dart';

List<int?> zmanim(double latitude, double longitude, List<DateTime> dates) {
  final result = <int?>[];
  for (final date in dates) {
    final zc = ComplexZmanimCalendar.intGeoLocation(GeoLocation.setLocation('', latitude, longitude, date))
      ..setCalendar(date);
    for (final zman in [zc.getSunrise(), zc.getSunset(), zc.getChatzos()]) {
      result.add(zman?.millisecondsSinceEpoch);
    }
  }
  return result;
}

void main(List<String> args) {
  final dates = [for (final day in args.skip(2)) DateTime.parse('${day}T00:00:00Z')];
  print(zmanim(double.parse(args[0]), double.parse(args[1]), dates).join(','));
}
