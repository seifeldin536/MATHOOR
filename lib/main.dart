import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/rendering.dart';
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
import 'widgets/expressive_widgets.dart';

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
              title: 'مأثور',
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              themeMode: appState.themeMode,
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                dynamicScheme: useDynamic ? lightDynamic : null,
                useAmoled: false,
              ),
              darkTheme: AppTheme.buildTheme(
                brightness: Brightness.dark,
                dynamicScheme: useDynamic ? darkDynamic : null,
                useAmoled: appState.useAmoled,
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
  bool _isNavCompact = false;

  static const _navItems = <({IconData icon, IconData selectedIcon, String label})>[
    (icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'الرئيسية'),
    (icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded, label: 'القرآن'),
    (icon: Icons.auto_stories_outlined, selectedIcon: Icons.auto_stories_rounded, label: 'الأذكار'),
    (icon: Icons.volunteer_activism_outlined, selectedIcon: Icons.volunteer_activism_rounded, label: 'الأدعية'),
    (icon: Icons.touch_app_outlined, selectedIcon: Icons.touch_app_rounded, label: 'المسبحة'),
  ];

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      _isNavCompact = false;
    });
  }

  Future<void> _openLastRead() async {
    final bookmark = widget.appState.lastRead;
    if (bookmark == null) {
      _selectTab(1);
      return;
    }
    final surah = await QuranService.getSurahByNumber(bookmark.surahNumber);
    if (!mounted) return;
    if (surah == null) {
      _selectTab(1);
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

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification.metrics.pixels <= 16) {
      if (_isNavCompact) setState(() => _isNavCompact = false);
      return false;
    }

    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.reverse && !_isNavCompact) {
        setState(() => _isNavCompact = true);
      } else if (notification.direction == ScrollDirection.forward &&
          _isNavCompact) {
        setState(() => _isNavCompact = false);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        appState: widget.appState,
        onNavigateTab: _selectTab,
        onOpenLastRead: _openLastRead,
      ),
      QuranScreen(appState: widget.appState),
      AdhkarScreen(appState: widget.appState),
      DuasScreen(appState: widget.appState),
      TasbihScreen(appState: widget.appState),
    ];

    return Scaffold(
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: FloatingMorphNavBar(
        selectedIndex: _currentIndex,
        onSelected: _selectTab,
        compact: _isNavCompact,
        items: _navItems,
      ),
    );
  }
}
