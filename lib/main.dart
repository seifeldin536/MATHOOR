import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/adhkar_screen.dart';
import 'screens/duas_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/surah_reader_screen.dart';
import 'screens/tasbih_screen.dart';
import 'services/adhan_notifications.dart';
import 'services/app_state.dart';
import 'services/quran_service.dart';
import 'theme/app_theme.dart';
import 'widgets/expressive_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(NoorApp(appState: appState));
  AdhanNotifications.attach(appState);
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
              scrollBehavior: const SmoothScrollBehavior(),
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
  final _navCompact = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _navCompact.dispose();
    super.dispose();
  }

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
    });
    _navCompact.value = false;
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
      _navCompact.value = false;
    } else if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.reverse) {
        _navCompact.value = true;
      } else if (notification.direction == ScrollDirection.forward) {
        _navCompact.value = false;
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
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: _navCompact,
        // تصغير بالـ scale: من غير إعادة تخطيط ولا قص للأسامي
        child: FloatingMorphNavBar(
          selectedIndex: _currentIndex,
          onSelected: _selectTab,
          compact: false,
          items: _navItems,
        ),
        builder: (context, compact, bar) => AnimatedScale(
          scale: compact ? 0.88 : 1,
          alignment: Alignment.bottomCenter,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          child: bar,
        ),
      ),
    );
  }
}

class SmoothScrollBehavior extends MaterialScrollBehavior {
  const SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
