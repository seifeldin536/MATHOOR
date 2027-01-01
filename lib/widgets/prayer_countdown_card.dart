import 'package:material_ui/material_ui.dart';

import '../services/prayer_service.dart';
import 'expressive_widgets.dart';

class PrayerCountdownCard extends StatelessWidget {
  const PrayerCountdownCard({
    super.key,
    required this.schedule,
    required this.onTap,
  });

  final DailyPrayerSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ExpressivePressable(
      onTap: onTap,
      pressedScale: 0.975,
      child: Card(
        color: scheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
        clipBehavior: Clip.antiAlias,
        child: IslamicPatternBackdrop(
          color: scheme.onPrimaryContainer.withValues(alpha: 0.08),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: scheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              schedule.city.name,
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الصلاة القادمة',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              schedule.nextPrayerLabel,
                              style: textTheme.headlineMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              PrayerService.formatTimeArabic(
                                schedule.nextPrayerTime,
                              ),
                              style: textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'متبقي',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimary.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                PrayerService.formatCountdown(
                                  schedule.remaining,
                                ),
                                style: textTheme.titleMedium?.copyWith(
                                  color: scheme.onPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    height: 1,
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: schedule.entries
                        .where((e) => e.key != 'sunrise')
                        .map(
                          (entry) => Column(
                            children: [
                              Text(
                                entry.label,
                                style: textTheme.labelSmall?.copyWith(
                                  color: entry.isNext
                                      ? scheme.primary
                                      : scheme.onPrimaryContainer
                                          .withValues(alpha: 0.78),
                                  fontWeight: entry.isNext
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                PrayerService.formatTimeArabic(entry.time),
                                style: textTheme.labelSmall?.copyWith(
                                  color: entry.isNext
                                      ? scheme.onPrimaryContainer
                                      : scheme.onPrimaryContainer
                                          .withValues(alpha: 0.9),
                                  fontWeight: entry.isNext
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
