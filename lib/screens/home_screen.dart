import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/adhkar_data.dart';
import '../data/duas_data.dart';
import '../services/app_state.dart';
import '../services/prayer_service.dart';
import '../theme/app_theme.dart';
import '../widgets/expressive_widgets.dart';
import '../widgets/prayer_countdown_card.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onOpenLastRead,
  });

  final AppState appState;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenLastRead;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير والبركة';
    if (hour < 17) return 'طاب يومك بذكر الله';
    return 'مساء الطمأنينة والسكينة';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final state = widget.appState;

    final dailyDua = kDuasList[DateTime.now().day % kDuasList.length];
    final morningCat = kDhikrCategories.first;
    final morningDone = state.completedCountForCategory(morningCat);
    final eveningCat = kDhikrCategories[1];
    final eveningDone = state.completedCountForCategory(eveningCat);
    final bookmark = state.lastRead;

    return CustomScrollView(
      slivers: [
        GlassSliverAppBar(
          expandedHeight: 104,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مأثور',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _greeting(),
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'مواقيت الصلاة',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PrayerTimesScreen(appState: state),
                  ),
                );
              },
              icon: const Icon(Icons.schedule_rounded),
            ),
            IconButton(
              tooltip: 'الإعدادات',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(appState: state),
                  ),
                );
              },
              icon: const Icon(Icons.settings_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          sliver: SliverList.list(
            children: [
              _EverySecond(
                builder: () => RepaintBoundary(
                  child: PrayerCountdownCard(
                schedule: PrayerService.calculate(
                  city: state.selectedCity,
                  method: state.calcMethod,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrayerTimesScreen(appState: state),
                    ),
                  );
                },
              ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.explore_rounded),
                  title: const Text('القبلة والبوصلة'),
                  subtitle: Text(state.selectedCity.name),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QiblaScreen(appState: state),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              // Continue reading Quran card with expressive shape & press feedback
              ExpressivePressable(
                onTap: widget.onOpenLastRead,
                child: Card(
                  color: scheme.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: widget.onOpenLastRead,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          ScallopedBadge(
                            size: 50,
                            lobes: 8,
                            depth: 0.1,
                            color: scheme.secondary,
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: scheme.onSecondary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bookmark != null
                                      ? 'متابعة القراءة'
                                      : 'ابدأ وردك القرآني',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.onSecondaryContainer
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                Text(
                                  bookmark != null
                                      ? '${bookmark.surahName} • آية ${bookmark.ayahNumber}'
                                      : 'المصحف الشريف كاملًا (114 سورة بدون إنترنت)',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: scheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: scheme.onSecondaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'الوصول السريع',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.wb_sunny_rounded,
                      title: 'أذكار الصباح',
                      subtitle: '$morningDone / ${morningCat.items.length}',
                      color: scheme.tertiaryContainer,
                      onColor: scheme.onTertiaryContainer,
                      onTap: () => widget.onNavigateTab(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.nights_stay_rounded,
                      title: 'أذكار المساء',
                      subtitle: '$eveningDone / ${eveningCat.items.length}',
                      color: scheme.surfaceContainerHigh,
                      onColor: scheme.onSurface,
                      onTap: () => widget.onNavigateTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.volunteer_activism_rounded,
                      title: 'الأدعية المأثورة',
                      subtitle: '${kDuasList.length} دعاء مصنّف',
                      color: scheme.surfaceContainerHigh,
                      onColor: scheme.onSurface,
                      onTap: () => widget.onNavigateTab(3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.touch_app_rounded,
                      title: 'المسبحة الإلكترونية',
                      subtitle: 'الإجمالي: ${state.tasbihTotal}',
                      color: scheme.surfaceContainerHigh,
                      onColor: scheme.onSurface,
                      onTap: () => widget.onNavigateTab(4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'دعاء اليوم',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                clipBehavior: Clip.antiAlias,
                child: IslamicPatternBackdrop(
                  color: scheme.primary.withValues(alpha: 0.06),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.format_quote_rounded,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              dailyDua.title,
                              style: textTheme.titleSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          dailyDua.text,
                          style: AppTheme.quranTextStyle(
                            context,
                            fontSize: 21,
                            height: 1.9,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          dailyDua.source,
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color onColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ExpressivePressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: onColor, size: 28),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: onColor.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// بيعيد بناء الجزء اللي جواه بس كل ثانية.
class _EverySecond extends StatefulWidget {
  const _EverySecond({required this.builder});

  final Widget Function() builder;

  @override
  State<_EverySecond> createState() => _EverySecondState();
}

class _EverySecondState extends State<_EverySecond> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder();
}
