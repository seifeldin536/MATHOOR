import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'expressive_widgets.dart';

class DhikrCounterCard extends StatelessWidget {
  const DhikrCounterCard({
    super.key,
    required this.item,
    required this.currentCount,
    required this.onTap,
  });

  final DhikrItem item;
  final int currentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDone = currentCount >= item.repeat;
    final progress = (currentCount / item.repeat).clamp(0.0, 1.0);
    final remaining = (item.repeat - currentCount).clamp(0, item.repeat);

    return ExpressivePressable(
      onTap: isDone ? null : onTap,
      pressedScale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isDone
              ? scheme.secondaryContainer.withValues(alpha: 0.52)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(isDone ? 24 : 28),
          border: Border.all(
            color: isDone
                ? scheme.secondary.withValues(alpha: 0.3)
                : scheme.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isDone ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.text,
                  style: AppTheme.quranTextStyle(
                    context,
                    fontSize: 22,
                    height: 1.9,
                    color: isDone
                        ? scheme.onSurface.withValues(alpha: 0.65)
                        : scheme.onSurface,
                  ),
                ),
                if (item.virtue != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.virtue!,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: progress),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedValue, _) {
                      return LinearProgressIndicator(
                        value: animatedValue,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: isDone ? scheme.secondary : scheme.primary,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (item.reference != null)
                      Expanded(
                        child: Text(
                          item.reference!,
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    else
                      const Spacer(),
                    IconButton(
                      tooltip: 'نسخ الذكر',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: item.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الذكر')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 19),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDone ? scheme.secondary : scheme.primary,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.touch_app_rounded,
                            size: 16,
                            color:
                                isDone ? scheme.onSecondary : scheme.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDone ? 'اكتمل' : '$remaining / ${item.repeat}',
                            style: textTheme.labelLarge?.copyWith(
                              color: isDone
                                  ? scheme.onSecondary
                                  : scheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
