import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/cities_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/prayer_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  IconData _iconForPrayer(String key) {
    return switch (key) {
      'fajr' => Icons.wb_twilight_rounded,
      'sunrise' => Icons.wb_sunny_outlined,
      'dhuhr' => Icons.wb_sunny_rounded,
      'asr' => Icons.light_mode_rounded,
      'maghrib' => Icons.nights_stay_outlined,
      'isha' => Icons.bedtime_rounded,
      _ => Icons.schedule_rounded,
    };
  }

  void _showCityPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: kPresetCities.length,
            itemBuilder: (context, index) {
              final city = kPresetCities[index];
              final selected = city.id == widget.appState.selectedCity.id;
              return ListTile(
                leading: const Icon(Icons.location_city_rounded),
                title: Text(city.displayName),
                subtitle: Text(city.defaultMethod.label),
                trailing: selected ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  widget.appState.setCity(city);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  void _showMethodPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: PrayerCalcMethod.values.map((method) {
              final selected = method == widget.appState.calcMethod;
              return ListTile(
                title: Text(method.label),
                trailing: selected ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  widget.appState.setCalcMethod(method);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final schedule = PrayerService.calculate(
          city: widget.appState.selectedCity,
          method: widget.appState.calcMethod,
        );

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text('مواقيت الصلاة'),
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
          ),
          body: Builder(
            builder: (context) => ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 8,
              16,
              32,
            ),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Text(
                        'الصلاة القادمة: ${schedule.nextPrayerLabel}',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          PrayerService.formatCountdown(schedule.remaining),
                          style: textTheme.displaySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'موعد الأذان: ${PrayerService.formatTimeArabic(schedule.nextPrayerTime)}',
                        style: textTheme.bodyMedium?.copyWith(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ...schedule.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    color: entry.isNext
                        ? scheme.secondaryContainer
                        : scheme.surfaceContainerLow,
                    child: ListTile(
                      leading: Icon(
                        _iconForPrayer(entry.key),
                        color: entry.isNext
                            ? scheme.onSecondaryContainer
                            : scheme.primary,
                      ),
                      title: Text(
                        entry.label,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight:
                              entry.isNext ? FontWeight.w800 : FontWeight.w600,
                          color: entry.isNext
                              ? scheme.onSecondaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                      trailing: Text(
                        PrayerService.formatTimeArabic(entry.time),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: entry.isNext
                              ? scheme.onSecondaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: scheme.surfaceContainerLow,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on_rounded),
                      title: const Text('المدينة'),
                      subtitle: Text(widget.appState.selectedCity.displayName),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _showCityPicker,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calculate_rounded),
                      title: const Text('طريقة الحساب'),
                      subtitle: Text(widget.appState.calcMethod.label),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _showMethodPicker,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
