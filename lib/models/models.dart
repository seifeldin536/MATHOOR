import 'package:material_ui/material_ui.dart';

class Ayah {
  const Ayah({
    required this.numberInSurah,
    required this.text,
    required this.juz,
    required this.page,
  });

  final int numberInSurah;
  final String text;
  final int juz;
  final int page;

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      numberInSurah: json['n'] as int,
      text: json['t'] as String,
      juz: json['j'] as int,
      page: json['p'] as int,
    );
  }
}

class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.revelationType,
    required this.numberOfAyahs,
    required this.juz,
    required this.ayahs,
    required this.searchableName,
  });

  final int number;
  final String name;
  final String englishName;
  final String revelationType;
  final int numberOfAyahs;
  final int juz;
  final List<Ayah> ayahs;
  final String searchableName;

  bool get isMeccan => revelationType == 'Meccan';
  String get revelationLabel => isMeccan ? 'مكية' : 'مدنية';
  bool get hasSeparateBasmala => number != 1 && number != 9;

  factory Surah.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    final ayahsJson = json['ayahs'] as List<dynamic>;
    return Surah(
      number: json['number'] as int,
      name: name,
      englishName: json['englishName'] as String,
      revelationType: json['revelationType'] as String,
      numberOfAyahs: json['numberOfAyahs'] as int,
      juz: json['juz'] as int,
      ayahs: ayahsJson
          .map((item) => Ayah.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      searchableName: normalizeArabic(name),
    );
  }

  static String normalizeArabic(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\uFEFF]'), '')
        .replaceAll('سورة', '')
        .replaceAll('ٱ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .trim()
        .toLowerCase();
  }
}

class QuranBookmark {
  const QuranBookmark({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahName;
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.text,
    required this.repeat,
    this.virtue,
    this.reference,
  });

  final String id;
  final String text;
  final int repeat;
  final String? virtue;
  final String? reference;
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<DhikrItem> items;
}

class DuaItem {
  const DuaItem({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.source,
  });

  final String id;
  final String category;
  final String title;
  final String text;
  final String source;
}

class TasbihPreset {
  const TasbihPreset({
    required this.id,
    required this.phrase,
    required this.subtitle,
    required this.defaultTarget,
  });

  final String id;
  final String phrase;
  final String subtitle;
  final int defaultTarget;
}

enum PrayerCalcMethod {
  egyptian('الهيئة المصرية العامة للمساحة'),
  ummAlQura('أم القرى (مكة المكرمة)'),
  muslimWorldLeague('رابطة العالم الإسلامي'),
  dubai('دبي / الإمارات'),
  kuwait('الكويت'),
  qatar('قطر'),
  karachi('جامعة العلوم الإسلامية بكراتشي');

  const PrayerCalcMethod(this.label);
  final String label;
}

class PrayerCity {
  const PrayerCity({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.defaultMethod,
    required this.utcOffsetHours,
  });

  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final PrayerCalcMethod defaultMethod;
  final double utcOffsetHours;

  String get displayName => '$name، $country';
}
