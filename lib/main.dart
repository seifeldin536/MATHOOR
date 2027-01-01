import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/adhkar_screen.dart';
import 'screens/duas_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/surah_reader_screen.dart';
import 'screens/tasbih_screen.dart';
import 'services/app_state.dart';
import 'services/quran_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(NoorApp(appState: appState));
}

class NoorApp extends StatelessWidget {
  const NoorApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return DynamicColorBuilder(
          builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
            final useDynamic = appState.useDynamicColor;
            return MaterialApp(
              title: 'نور المسلم',
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              themeMode: appState.themeMode,
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                dynamicScheme: useDynamic ? lightDynamic : null,
              ),
              darkTheme: AppTheme.buildTheme(
                brightness: Brightness.dark,
                dynamicScheme: useDynamic ? darkDynamic : null,
              ),
              home: MainShell(appState: appState),
            );
          },
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  Future<void> _openLastRead() async {
    final bookmark = widget.appState.lastRead;
    if (bookmark == null) {
      setState(() => _currentIndex = 1);
      return;
    }
    final surah = await QuranService.getSurahByNumber(bookmark.surahNumber);
    if (!mounted) return;
    if (surah == null) {
      setState(() => _currentIndex = 1);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          surah: surah,
          appState: widget.appState,
          initialAyah: bookmark.ayahNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        appState: widget.appState,
        onNavigateTab: (index) => setState(() => _currentIndex = index),
        onOpenLastRead: _openLastRead,
      ),
      QuranScreen(appState: widget.appState),
      AdhkarScreen(appState: widget.appState),
      DuasScreen(appState: widget.appState),
      TasbihScreen(appState: widget.appState),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'القرآن',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories_rounded),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: Icon(Icons.volunteer_activism_outlined),
            selectedIcon: Icon(Icons.volunteer_activism_rounded),
            label: 'الأدعية',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded),
            label: 'المسبحة',
          ),
        ],
      ),
    );
  }
}
