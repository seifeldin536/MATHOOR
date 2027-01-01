import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/cities_data.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key, required this.appState});

  final AppState appState;

  static const _targets = [33, 34, 99, 100, 0];

  Future<void> _onTapCount(BuildContext context) async {
    final reachedTarget = await appState.incrementTasbih();
    if (reachedTarget) {
      HapticFeedback.heavyImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'أحسنت! أتممت ${appState.tasbihTarget} من "${appState.activeTasbihPreset.phrase}"',
            ),
          ),
        );
      }
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _showPresetSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: kTasbihPresets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final preset = kTasbihPresets[index];
              final selected = preset.id == appState.tasbihPresetId;
              return ListTile(
                selected: selected,
                selectedTileColor:
                    Theme.of(context).colorScheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: Text(
                  preset.phrase,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${preset.subtitle} • الهدف الافتراضي ${preset.defaultTarget}',
                ),
                trailing: selected ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  appState.selectTasbihPreset(preset);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final preset = appState.activeTasbihPreset;
    final count = appState.tasbihCount;
    final target = appState.tasbihTarget;
    final progress = target <= 0 ? 1.0 : (count / target).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية'),
        actions: [
          IconButton(
            tooltip: 'تصفير العداد الحالي',
            onPressed: () {
              HapticFeedback.selectionClick();
              appState.resetTasbihCount();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // Phrase selector card
              Card(
                color: scheme.surfaceContainerHigh,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showPresetSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                preset.subtitle,
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                preset.phrase,
                                style: AppTheme.quranTextStyle(
                                  context,
                                  fontSize: 22,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.expand_more_rounded,
                            color: scheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Target chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: _targets.map((t) {
                  return ChoiceChip(
                    label: Text(t == 0 ? 'مفتوح' : '$t'),
                    selected: target == t,
                    onSelected: (_) => appState.setTasbihTarget(t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // Interactive circular counter (scales cleanly on compact/landscape screens)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: GestureDetector(
                        onTap: () => _onTapCount(context),
                        child: SizedBox(
                          width: 248,
                          height: 248,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 248,
                                height: 248,
                                child: CircularProgressIndicator(
                                  value: target <= 0 ? 0.0 : progress,
                                  strokeWidth: 14,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  color: scheme.primary,
                                ),
                              ),
                              Container(
                                width: 204,
                                height: 204,
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '$count',
                                      style: textTheme.displayLarge?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      target > 0
                                          ? 'من $target'
                                          : 'اضغط للتسبيح',
                                      style: textTheme.labelLarge?.copyWith(
                                        color: scheme.onPrimaryContainer
                                            .withValues(alpha: 0.78),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Bottom total card
              Card(
                color: scheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              color: scheme.onSecondaryContainer),
                          const SizedBox(width: 8),
                          Text(
                            'إجمالي التسبيحات',
                            style: textTheme.titleSmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${appState.tasbihTotal}',
                        style: textTheme.titleLarge?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
