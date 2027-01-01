import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/models.dart';

class QuranService {
  QuranService._();

  static List<Surah>? _cache;

  static Future<List<Surah>> loadSurahs() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/quran_uthmani.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cache = list
        .map((item) => Surah.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    return _cache!;
  }

  static Future<Surah?> getSurahByNumber(int number) async {
    final surahs = await loadSurahs();
    for (final surah in surahs) {
      if (surah.number == number) return surah;
    }
    return null;
  }
}
