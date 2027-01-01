import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cities_data.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  AppState({SharedPreferences? prefs}) {
    _prefs = prefs;
    if (prefs != null) {
      _loadFromPrefs(prefs);
    }
  }

  static const _kThemeMode = 'theme_mode';
  static const _kUseDynamicColor = 'use_dynamic_color';
  static const _kUseAmoled = 'use_amoled';
  static const _kQuranFontSize = 'quran_font_size';
  static const _kCityId = 'city_id';
  static const _kCalcMethod = 'calc_method';
  static const _kBookmarkSurah = 'bookmark_surah';
  static const _kBookmarkAyah = 'bookmark_ayah';
  static const _kBookmarkName = 'bookmark_name';
  static const _kTasbihPreset = 'tasbih_preset';
  static const _kTasbihCount = 'tasbih_count';
  static const _kTasbihTarget = 'tasbih_target';
  static const _kTasbihTotal = 'tasbih_total';
  static const _kAdhkarDate = 'adhkar_date';
  static const _kAdhkarProgress = 'adhkar_progress';
  static const _kFavoriteDuas = 'favorite_duas';

  SharedPreferences? _prefs;

  bool _adhanSound = true;
  bool get adhanSound => _adhanSound;

  Future<void> setAdhanSound(bool value) async {
    _adhanSound = value;
    notifyListeners();
    await _prefs?.setBool('adhan_sound', value);
  }

  bool _adhanEnabled = false;
  bool get adhanEnabled => _adhanEnabled;

  Future<void> setAdhanEnabled(bool value) async {
    _adhanEnabled = value;
    notifyListeners();
    await _prefs?.setBool('adhan_enabled', value);
  }

  ThemeMode _themeMode = ThemeMode.system;
  bool _useDynamicColor = true;
  bool _useAmoled = true;
  double _quranFontSize = 26;
  PrayerCity _selectedCity = kPresetCities.first;
  PrayerCalcMethod _calcMethod = PrayerCalcMethod.egyptian;
  QuranBookmark? _lastRead;
  String _tasbihPresetId = kTasbihPresets.first.id;
  int _tasbihCount = 0;
  int _tasbihTarget = 33;
  int _tasbihTotal = 0;
  Map<String, int> _adhkarProgress = {};
  Set<String> _favoriteDuaIds = {};
  bool _initialized = false;

  bool get initialized => _initialized;
  ThemeMode get themeMode => _themeMode;
  bool get useDynamicColor => _useDynamicColor;
  bool get useAmoled => _useAmoled;
  double get quranFontSize => _quranFontSize;
  PrayerCity get selectedCity => _selectedCity;
  PrayerCalcMethod get calcMethod => _calcMethod;
  QuranBookmark? get lastRead => _lastRead;
  String get tasbihPresetId => _tasbihPresetId;
  int get tasbihCount => _tasbihCount;
  int get tasbihTarget => _tasbihTarget;
  int get tasbihTotal => _tasbihTotal;
  Set<String> get favoriteDuaIds => Set.unmodifiable(_favoriteDuaIds);

  TasbihPreset get activeTasbihPreset {
    return kTasbihPresets.firstWhere(
      (p) => p.id == _tasbihPresetId,
      orElse: () => kTasbihPresets.first,
    );
  }

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _loadFromPrefs(_prefs!);
    _initialized = true;
    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    _adhanSound = prefs.getBool('adhan_sound') ?? true;
    _adhanEnabled = prefs.getBool('adhan_enabled') ?? false;

    final modeIndex = prefs.getInt(_kThemeMode);
    if (modeIndex != null &&
        modeIndex >= 0 &&
        modeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[modeIndex];
    }

    _useDynamicColor = prefs.getBool(_kUseDynamicColor) ?? true;
    _useAmoled = prefs.getBool(_kUseAmoled) ?? true;
    _quranFontSize = (prefs.getDouble(_kQuranFontSize) ?? 26).clamp(18, 40);

    final cityId = prefs.getString(_kCityId);
    if (cityId != null) {
      _selectedCity = kPresetCities.firstWhere(
        (c) => c.id == cityId,
        orElse: () => kPresetCities.first,
      );
    }

    final methodName = prefs.getString(_kCalcMethod);
    if (methodName != null) {
      _calcMethod = PrayerCalcMethod.values.firstWhere(
        (m) => m.name == methodName,
        orElse: () => _selectedCity.defaultMethod,
      );
    } else {
      _calcMethod = _selectedCity.defaultMethod;
    }

    final bSurah = prefs.getInt(_kBookmarkSurah);
    final bAyah = prefs.getInt(_kBookmarkAyah);
    final bName = prefs.getString(_kBookmarkName);
    if (bSurah != null && bAyah != null && bName != null) {
      _lastRead = QuranBookmark(
        surahNumber: bSurah,
        ayahNumber: bAyah,
        surahName: bName,
      );
    }

    _tasbihPresetId = prefs.getString(_kTasbihPreset) ?? kTasbihPresets.first.id;
    _tasbihCount = prefs.getInt(_kTasbihCount) ?? 0;
    _tasbihTarget = prefs.getInt(_kTasbihTarget) ?? 33;
    _tasbihTotal = prefs.getInt(_kTasbihTotal) ?? 0;

    final savedDate = prefs.getString(_kAdhkarDate);
    if (savedDate == _todayKey()) {
      final rawProgress = prefs.getString(_kAdhkarProgress);
      if (rawProgress != null) {
        final decoded = jsonDecode(rawProgress) as Map<String, dynamic>;
        _adhkarProgress = decoded.map((k, v) => MapEntry(k, v as int));
      }
    } else {
      _adhkarProgress = {};
    }

    _favoriteDuaIds = (prefs.getStringList(_kFavoriteDuas) ?? []).toSet();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs?.setInt(_kThemeMode, mode.index);
  }

  Future<void> setUseDynamicColor(bool value) async {
    _useDynamicColor = value;
    notifyListeners();
    await _prefs?.setBool(_kUseDynamicColor, value);
  }

  Future<void> setUseAmoled(bool value) async {
    _useAmoled = value;
    notifyListeners();
    await _prefs?.setBool(_kUseAmoled, value);
  }

  Future<void> setQuranFontSize(double size) async {
    _quranFontSize = size.clamp(18, 40);
    notifyListeners();
    await _prefs?.setDouble(_kQuranFontSize, _quranFontSize);
  }

  Future<void> setCity(PrayerCity city, {bool applyDefaultMethod = true}) async {
    _selectedCity = city;
    if (applyDefaultMethod) {
      _calcMethod = city.defaultMethod;
      await _prefs?.setString(_kCalcMethod, _calcMethod.name);
    }
    notifyListeners();
    await _prefs?.setString(_kCityId, city.id);
  }

  Future<void> setCalcMethod(PrayerCalcMethod method) async {
    _calcMethod = method;
    notifyListeners();
    await _prefs?.setString(_kCalcMethod, method.name);
  }

  Future<void> saveBookmark({
    required int surahNumber,
    required int ayahNumber,
    required String surahName,
  }) async {
    _lastRead = QuranBookmark(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      surahName: surahName,
    );
    notifyListeners();
    await _prefs?.setInt(_kBookmarkSurah, surahNumber);
    await _prefs?.setInt(_kBookmarkAyah, ayahNumber);
    await _prefs?.setString(_kBookmarkName, surahName);
  }

  // Tasbih
  Future<void> selectTasbihPreset(TasbihPreset preset) async {
    _tasbihPresetId = preset.id;
    _tasbihCount = 0;
    _tasbihTarget = preset.defaultTarget;
    notifyListeners();
    await _prefs?.setString(_kTasbihPreset, preset.id);
    await _prefs?.setInt(_kTasbihCount, 0);
    await _prefs?.setInt(_kTasbihTarget, preset.defaultTarget);
  }

  Future<void> setTasbihTarget(int target) async {
    _tasbihTarget = target;
    notifyListeners();
    await _prefs?.setInt(_kTasbihTarget, target);
  }

  Future<bool> incrementTasbih() async {
    _tasbihCount += 1;
    _tasbihTotal += 1;
    final reachedTarget = _tasbihTarget > 0 && _tasbihCount == _tasbihTarget;
    notifyListeners();
    await _prefs?.setInt(_kTasbihCount, _tasbihCount);
    await _prefs?.setInt(_kTasbihTotal, _tasbihTotal);
    return reachedTarget;
  }

  Future<void> resetTasbihCount() async {
    _tasbihCount = 0;
    notifyListeners();
    await _prefs?.setInt(_kTasbihCount, 0);
  }

  // Adhkar progress
  int getDhikrProgress(String id) => _adhkarProgress[id] ?? 0;

  int completedCountForCategory(DhikrCategory category) {
    return category.items
        .where((item) => getDhikrProgress(item.id) >= item.repeat)
        .length;
  }

  Future<bool> incrementDhikr(DhikrItem item) async {
    final current = _adhkarProgress[item.id] ?? 0;
    if (current >= item.repeat) return false;
    final next = current + 1;
    _adhkarProgress[item.id] = next;
    notifyListeners();
    await _persistAdhkar();
    return next >= item.repeat;
  }

  Future<void> resetDhikrCategory(DhikrCategory category) async {
    for (final item in category.items) {
      _adhkarProgress.remove(item.id);
    }
    notifyListeners();
    await _persistAdhkar();
  }

  Future<void> resetAllProgress() async {
    _adhkarProgress = {};
    _tasbihCount = 0;
    _tasbihTotal = 0;
    notifyListeners();
    await _persistAdhkar();
    await _prefs?.setInt(_kTasbihCount, 0);
    await _prefs?.setInt(_kTasbihTotal, 0);
  }

  Future<void> _persistAdhkar() async {
    await _prefs?.setString(_kAdhkarDate, _todayKey());
    await _prefs?.setString(_kAdhkarProgress, jsonEncode(_adhkarProgress));
  }

  // Favorite Duas
  bool isDuaFavorite(String id) => _favoriteDuaIds.contains(id);

  Future<void> toggleFavoriteDua(String id) async {
    if (_favoriteDuaIds.contains(id)) {
      _favoriteDuaIds.remove(id);
    } else {
      _favoriteDuaIds.add(id);
    }
    notifyListeners();
    await _prefs?.setStringList(_kFavoriteDuas, _favoriteDuaIds.toList());
  }
}
