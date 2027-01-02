import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/adhkar_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/dhikr_counter_card.dart';
import '../widgets/expressive_widgets.dart';

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        const GlassSliverAppBar(
          title: Text('الأذكار اليومية'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          sliver: SliverList.separated(
            itemCount: kDhikrCategories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final category = kDhikrCategories[index];
              final done = appState.completedCountForCategory(category);
              final total = category.items.length;
              final progress = total == 0 ? 0.0 : done / total;
              final isAllDone = done >= total;

              return ExpressivePressable(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AdhkarDetailScreen(
                        category: category,
                        appState: appState,
                      ),
                    ),
                  );
                },
                child: Card(
                  color: isAllDone
                      ? scheme.secondaryContainer.withValues(alpha: 0.65)
                      : scheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdhkarDetailScreen(
                            category: category,
                            appState: appState,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              ScallopedBadge(
                                size: 54,
                                lobes: 8,
                                depth: 0.09,
                                color: isAllDone
                                    ? scheme.secondary
                                    : scheme.primaryContainer,
                                child: Icon(
                                  isAllDone
                                      ? Icons.check_circle_rounded
                                      : category.icon,
                                  color: isAllDone
                                      ? scheme.onSecondary
                                      : scheme.onPrimaryContainer,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      category.title,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      category.subtitle,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$done / $total',
                                style: textTheme.labelLarge?.copyWith(
                                  color: isAllDone
                                      ? scheme.secondary
                                      : scheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: progress),
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              builder: (context, val, _) {
                                return LinearProgressIndicator(
                                  value: val,
                                  minHeight: 7,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  color: isAllDone
                                      ? scheme.secondary
                                      : scheme.primary,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdhkarDetailScreen extends StatelessWidget {
  const AdhkarDetailScreen({
    super.key,
    required this.category,
    required this.appState,
  });

  final DhikrCategory category;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final done = appState.completedCountForCategory(category);
        final total = category.items.length;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Text(category.title),
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
            actions: [
              IconButton(
                tooltip: 'إعادة العداد',
                onPressed: () {
                  appState.resetDhikrCategory(category);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تمت إعادة عداد ${category.title}'),
                    ),
                  );
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 4),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(6),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 4,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ),
          body: Builder(
            builder: (context) => ListView.separated(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 16,
              16,
              36,
            ),
            itemCount: category.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = category.items[index];
              final current = appState.getDhikrProgress(item.id);
              return DhikrCounterCard(
                item: item,
                currentCount: current,
                onTap: () async {
                  final finished = await appState.incrementDhikr(item);
                  if (finished) {
                    HapticFeedback.mediumImpact();
                  } else {
                    HapticFeedback.lightImpact();
                  }
                },
              );
            },
          ),
          ),
        );
      },
    );
  }
}
