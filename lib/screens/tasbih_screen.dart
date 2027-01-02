import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/cities_data.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/expressive_widgets.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const _targets = [33, 34, 99, 100, 0];
  bool _isPressed = false;
  double _rotationTurns = 0;

  Future<void> _onTapCount(BuildContext context) async {
    setState(() => _rotationTurns += 1 / 24);
    final reachedTarget = await widget.appState.incrementTasbih();
    if (reachedTarget) {
      HapticFeedback.heavyImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'أحسنت! أتممت ${widget.appState.tasbihTarget} من "${widget.appState.activeTasbihPreset.phrase}"',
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
              final selected = preset.id == widget.appState.tasbihPresetId;
              return ListTile(
                selected: selected,
                selectedTileColor:
                    Theme.of(context).colorScheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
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
                  widget.appState.selectTasbihPreset(preset);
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
    final preset = widget.appState.activeTasbihPreset;
    final count = widget.appState.tasbihCount;
    final target = widget.appState.tasbihTarget;
    final progress = target <= 0 ? 1.0 : (count / target).clamp(0.0, 1.0);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية'),
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
        actions: [
          IconButton(
            tooltip: 'تصفير العداد الحالي',
            onPressed: () {
              HapticFeedback.selectionClick();
              widget.appState.resetTasbihCount();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          child: Column(
            children: [
              // Phrase selector card
              ExpressivePressable(
                onTap: () => _showPresetSheet(context),
                child: Card(
                  color: scheme.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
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
                          Icon(
                            Icons.expand_more_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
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
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      widget.appState.setTasbihTarget(t);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // Expressive rotating scalloped counter with instant finger feedback
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Listener(
                        onPointerDown: (_) => setState(() => _isPressed = true),
                        onPointerUp: (_) => setState(() => _isPressed = false),
                        onPointerCancel: (_) =>
                            setState(() => _isPressed = false),
                        child: GestureDetector(
                          onTap: () => _onTapCount(context),
                          child: AnimatedScale(
                            scale: _isPressed ? 0.91 : 1.0,
                            duration: Duration(milliseconds: _isPressed ? 85 : 260),
                            curve: _isPressed
                                ? Curves.easeOutCubic
                                : Curves.elasticOut,
                            child: SizedBox(
                              width: 266,
                              height: 266,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Rotating Material 3 Expressive scalloped outer halo
                                  AnimatedRotation(
                                    turns: _rotationTurns,
                                    duration:
                                        const Duration(milliseconds: 360),
                                    curve: Curves.easeOutBack,
                                    child: ScallopedBadge(
                                      size: 262,
                                      lobes: 12,
                                      depth: 0.055,
                                      color: scheme.primaryContainer
                                          .withValues(alpha: 0.42),
                                      borderColor: scheme.primary
                                          .withValues(alpha: 0.25),
                                      borderWidth: 1.5,
                                      child: const SizedBox.shrink(),
                                    ),
                                  ),
                                  // Smooth progress arc
                                  SizedBox(
                                    width: 222,
                                    height: 222,
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        end: target <= 0 ? 0.0 : progress,
                                      ),
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, val, _) {
                                        return CircularProgressIndicator(
                                          value: val,
                                          strokeWidth: 12,
                                          strokeCap: StrokeCap.round,
                                          backgroundColor:
                                              scheme.surfaceContainerHighest,
                                          color: scheme.primary,
                                        );
                                      },
                                    ),
                                  ),
                                  // Tactile center medallion
                                  AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 160),
                                    width: _isPressed ? 186 : 192,
                                    height: _isPressed ? 186 : 192,
                                    decoration: BoxDecoration(
                                      color: _isPressed
                                          ? scheme.primary
                                          : scheme.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 140,
                                          ),
                                          transitionBuilder: (child, anim) {
                                            return ScaleTransition(
                                              scale: anim,
                                              child: child,
                                            );
                                          },
                                          child: Text(
                                            '$count',
                                            key: ValueKey<int>(count),
                                            style: textTheme.displayLarge
                                                ?.copyWith(
                                              color: _isPressed
                                                  ? scheme.onPrimary
                                                  : scheme.onPrimaryContainer,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          target > 0
                                              ? 'من $target'
                                              : 'اضغط للتسبيح',
                                          style: textTheme.labelLarge?.copyWith(
                                            color: (_isPressed
                                                    ? scheme.onPrimary
                                                    : scheme.onPrimaryContainer)
                                                .withValues(alpha: 0.8),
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
                ),
              ),
              const SizedBox(height: 12),
              // Bottom total card
              Card(
                color: scheme.secondaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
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
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: scheme.onSecondaryContainer,
                          ),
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
                        '${widget.appState.tasbihTotal}',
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
