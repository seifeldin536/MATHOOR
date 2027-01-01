import 'package:adhan/adhan.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.key,
    required this.label,
    required this.time,
    required this.isNext,
  });

  final String key;
  final String label;
  final DateTime time;
  final bool isNext;
}

class DailyPrayerSchedule {
  const DailyPrayerSchedule({
    required this.entries,
    required this.nextPrayerLabel,
    required this.nextPrayerTime,
    required this.remaining,
    required this.city,
  });

  final List<PrayerTimeEntry> entries;
  final String nextPrayerLabel;
  final DateTime nextPrayerTime;
  final Duration remaining;
  final PrayerCity city;
}

class PrayerService {
  PrayerService._();

  static const _zones = {
    'cairo': 'Africa/Cairo',
    'alexandria': 'Africa/Cairo',
    'giza': 'Africa/Cairo',
    'mansoura': 'Africa/Cairo',
    'aswan': 'Africa/Cairo',
    'makkah': 'Asia/Riyadh',
    'madinah': 'Asia/Riyadh',
    'riyadh': 'Asia/Riyadh',
    'dubai': 'Asia/Dubai',
    'amman': 'Asia/Amman',
    'kuwait': 'Asia/Kuwait',
    'doha': 'Asia/Qatar',
    'casablanca': 'Africa/Casablanca',
    'istanbul': 'Europe/Istanbul',
  };

  static bool _tzReady = false;

  /// فرق توقيت المدينة في اللحظة دي، شامل التوقيت الصيفي.
  static Duration offsetFor(PrayerCity city, DateTime instant) {
    final zone = _zones[city.id];
    if (zone == null) {
      return Duration(minutes: (city.utcOffsetHours * 60).round());
    }
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
    return tz.TZDateTime.from(instant, tz.getLocation(zone)).timeZoneOffset;
  }

  static CalculationParameters _paramsFor(PrayerCalcMethod method) {
    final calc = switch (method) {
      PrayerCalcMethod.egyptian => CalculationMethod.egyptian,
      PrayerCalcMethod.ummAlQura => CalculationMethod.umm_al_qura,
      PrayerCalcMethod.muslimWorldLeague =>
        CalculationMethod.muslim_world_league,
      PrayerCalcMethod.dubai => CalculationMethod.dubai,
      PrayerCalcMethod.kuwait => CalculationMethod.kuwait,
      PrayerCalcMethod.qatar => CalculationMethod.qatar,
      PrayerCalcMethod.karachi => CalculationMethod.karachi,
    };
    final params = calc.getParameters();
    params.madhab = Madhab.shafi;
    return params;
  }

  /// Computes prayer times for [city] and returns them in the city's local wall-clock time.
  static DailyPrayerSchedule calculate({
    required PrayerCity city,
    required PrayerCalcMethod method,
    DateTime? now,
  }) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final offset = offsetFor(city, currentUtc);
    final cityNow = currentUtc.add(offset);

    final coordinates = Coordinates(city.latitude, city.longitude);
    final params = _paramsFor(method);

    final todayComponents = DateComponents(cityNow.year, cityNow.month, cityNow.day);
    final todayTimes = PrayerTimes.utcOffset(
      coordinates,
      todayComponents,
      params,
      offset,
    );

    final rawList = <({String key, String label, DateTime time})>[
      (key: 'fajr', label: 'الفجر', time: _asCityWallClock(todayTimes.fajr)),
      (
        key: 'sunrise',
        label: 'الشروق',
        time: _asCityWallClock(todayTimes.sunrise),
      ),
      (key: 'dhuhr', label: 'الظهر', time: _asCityWallClock(todayTimes.dhuhr)),
      (key: 'asr', label: 'العصر', time: _asCityWallClock(todayTimes.asr)),
      (
        key: 'maghrib',
        label: 'المغرب',
        time: _asCityWallClock(todayTimes.maghrib),
      ),
      (key: 'isha', label: 'العشاء', time: _asCityWallClock(todayTimes.isha)),
    ];

    final cityNowWall = DateTime(
      cityNow.year,
      cityNow.month,
      cityNow.day,
      cityNow.hour,
      cityNow.minute,
      cityNow.second,
    );

    String nextKey = 'fajr';
    String nextLabel = 'الفجر';
    DateTime nextTime;

    final upcoming = rawList
        .where((e) => e.key != 'sunrise' && e.time.isAfter(cityNowWall))
        .toList();

    if (upcoming.isNotEmpty) {
      nextKey = upcoming.first.key;
      nextLabel = upcoming.first.label;
      nextTime = upcoming.first.time;
    } else {
      final tomorrow = cityNowWall.add(const Duration(days: 1));
      final tomorrowComponents =
          DateComponents(tomorrow.year, tomorrow.month, tomorrow.day);
      final tomorrowTimes = PrayerTimes.utcOffset(
        coordinates,
        tomorrowComponents,
        params,
        offsetFor(city, currentUtc.add(const Duration(days: 1))),
      );
      nextKey = 'fajr';
      nextLabel = 'الفجر';
      nextTime = _asCityWallClock(tomorrowTimes.fajr);
    }

    final remaining = nextTime.difference(cityNowWall);
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;

    final entries = rawList
        .map(
          (e) => PrayerTimeEntry(
            key: e.key,
            label: e.label,
            time: e.time,
            isNext: e.key == nextKey && upcoming.isNotEmpty,
          ),
        )
        .toList(growable: false);

    return DailyPrayerSchedule(
      entries: entries,
      nextPrayerLabel: nextLabel,
      nextPrayerTime: nextTime,
      remaining: safeRemaining,
      city: city,
    );
  }

  /// مواقيت يوم بتوقيت UTC (لحظات مطلقة للإشعارات)، من غير الشروق.
  static Map<String, DateTime> utcTimes({
    required PrayerCity city,
    required PrayerCalcMethod method,
    required DateTime day,
  }) {
    final t = PrayerTimes.utcOffset(
      Coordinates(city.latitude, city.longitude),
      DateComponents(day.year, day.month, day.day),
      _paramsFor(method),
      Duration.zero,
    );
    DateTime utc(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day, d.hour, d.minute);
    return {
      'الفجر': utc(t.fajr),
      'الظهر': utc(t.dhuhr),
      'العصر': utc(t.asr),
      'المغرب': utc(t.maghrib),
      'العشاء': utc(t.isha),
    };
  }

  static DateTime _asCityWallClock(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second);
  }

  static String formatTimeArabic(DateTime time) {
    final hour24 = time.hour;
    final period = hour24 >= 12 ? 'م' : 'ص';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String formatCountdown(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
