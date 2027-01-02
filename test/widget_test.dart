import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noor_app/data/cities_data.dart';
import 'package:noor_app/main.dart';
import 'package:noor_app/models/models.dart';
import 'package:noor_app/services/app_state.dart';
import 'package:noor_app/services/prayer_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PrayerService', () {
    test('calculates ordered daily prayers for Cairo', () {
      final cairo = kPresetCities.firstWhere((c) => c.id == 'cairo');
      final schedule = PrayerService.calculate(
        city: cairo,
        method: PrayerCalcMethod.egyptian,
        now: DateTime.utc(2027, 1, 1, 8, 0),
      );

      expect(schedule.entries.length, 6);
      expect(schedule.entries.first.label, 'الفجر');
      expect(schedule.entries.last.label, 'العشاء');
      expect(schedule.remaining.inSeconds, greaterThanOrEqualTo(0));
    });
  });

  group('Surah normalization', () {
    test('normalizes Arabic diacritics and prefix for search', () {
      expect(
        Surah.normalizeArabic('سُورَةُ ٱلْفَاتِحَةِ'),
        equals('الفاتحه'),
      );
    });
  });

  testWidgets('App loads in Arabic RTL and increments Tasbih', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs: prefs);

    await tester.pumpWidget(NoorApp(appState: state));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('مأثور'), findsWidgets);
    expect(find.byTooltip('الرئيسية'), findsOneWidget);
    expect(find.byTooltip('القرآن'), findsOneWidget);
    expect(find.byTooltip('الأذكار'), findsOneWidget);
    expect(find.byTooltip('الأدعية'), findsOneWidget);
    expect(find.byTooltip('المسبحة'), findsOneWidget);

    // Switch to Tasbih tab and tap counter
    await tester.tap(find.byTooltip('المسبحة'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('المسبحة الإلكترونية'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2)); // main counter + total

    await tester.tap(find.text('من 33'));
    await tester.pump();

    expect(state.tasbihCount, 1);
    expect(state.tasbihTotal, 1);
  });
}
