import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Gives any card or button instant finger-down spring feedback & subtle corner morph.
class ExpressivePressable extends StatefulWidget {
  const ExpressivePressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.enableHaptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;

  @override
  State<ExpressivePressable> createState() => _ExpressivePressableState();
}

class _ExpressivePressableState extends State<ExpressivePressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onPointerUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onPointerCancel: widget.onTap == null ? null : (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 95 : 220),
        curve: _pressed ? Curves.easeOutCubic : Curves.elasticOut,
        child: widget.enableHaptic && widget.onTap != null
            ? GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onTap?.call();
                },
                child: widget.child,
              )
            : widget.child,
      ),
    );
  }
}

/// Material 3 Expressive scalloped / star-badge shape (Rub el Hizb inspired).
class ScallopedBadge extends StatelessWidget {
  const ScallopedBadge({
    super.key,
    required this.size,
    required this.color,
    required this.child,
    this.lobes = 8,
    this.depth = 0.11,
    this.rotation = 0,
    this.borderColor,
    this.borderWidth = 0,
  });

  final double size;
  final Color color;
  final Widget child;
  final int lobes;
  final double depth;
  final double rotation;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ScallopedPainter(
          color: color,
          lobes: lobes,
          depth: depth,
          rotation: rotation,
          borderColor: borderColor,
          borderWidth: borderWidth,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _ScallopedPainter extends CustomPainter {
  const _ScallopedPainter({
    required this.color,
    required this.lobes,
    required this.depth,
    required this.rotation,
    this.borderColor,
    this.borderWidth = 0,
  });

  final Color color;
  final int lobes;
  final double depth;
  final double rotation;
  final Color? borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = (math.min(size.width, size.height) / 2) * (1 - depth);
    final amplitude = baseRadius * depth;
    const steps = 120;

    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * 2 * math.pi;
      final r = baseRadius + math.cos(lobes * t) * amplitude;
      final angle = t + rotation;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(path, fillPaint);

    if (borderColor != null && borderWidth > 0) {
      final strokePaint = Paint()
        ..color = borderColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..isAntiAlias = true;
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScallopedPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.lobes != lobes ||
        oldDelegate.depth != depth ||
        oldDelegate.rotation != rotation ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth;
  }
}

/// Subtle ornamental Material You wave/arch overlay for hero cards.
class IslamicPatternBackdrop extends StatelessWidget {
  const IslamicPatternBackdrop({
    super.key,
    required this.color,
    this.child,
  });

  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GeometricBackdropPainter(color: color),
      child: child,
    );
  }
}

class _GeometricBackdropPainter extends CustomPainter {
  const _GeometricBackdropPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.45)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Decorative corner 8-pointed star arcs
    final c = Offset(size.width * 0.14, size.height * 0.25);
    canvas.drawCircle(c, size.height * 0.42, fillPaint);
    canvas.drawCircle(c, size.height * 0.56, paint);

    // Subtle geometric rotated squares on the trailing side
    final rCenter = Offset(size.width * 0.9, size.height * 0.85);
    final sqSize = size.height * 0.55;
    for (final angle in [0.0, math.pi / 4]) {
      canvas.save();
      canvas.translate(rCenter.dx, rCenter.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: sqSize, height: sqSize),
          const Radius.circular(14),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricBackdropPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Modern floating Material 3 Expressive rounded pill navigation bar
/// that smoothly shrinks/compacts on scroll down and expands on scroll up.
class FloatingMorphNavBar extends StatelessWidget {
  const FloatingMorphNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.compact,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;
  final List<({IconData icon, IconData selectedIcon, String label})> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: compact ? 8 : 14,
          left: compact ? 36 : 16,
          right: compact ? 36 : 16,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: compact ? 56 : 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(compact ? 28 : 36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                blurRadius: compact ? 14 : 24,
                offset: Offset(0, compact ? 4 : 8),
                // الظل برا بس، عشان ميغمقش الزجاج
                blurStyle: BlurStyle.outer,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(compact ? 28 : 36),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 10,
                  vertical: compact ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: (isDark
                          ? scheme.surfaceContainerHigh
                          : scheme.surfaceContainerHighest)
                      .withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(compact ? 28 : 36),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = index == selectedIndex;
                    return Expanded(
                      child: _NavPillItem(
                        icon: isSelected ? item.selectedIcon : item.icon,
                        label: item.label,
                        selected: isSelected,
                        compact: compact,
                        textTheme: textTheme,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onSelected(index);
                        },
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatefulWidget {
  const _NavPillItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.textTheme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  State<_NavPillItem> createState() => _NavPillItemState();
}

class _NavPillItemState extends State<_NavPillItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1.0,
          duration: Duration(milliseconds: _pressed ? 90 : 220),
          curve: _pressed ? Curves.easeOut : Curves.elasticOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 4 : 6,
              vertical: widget.compact ? 6 : 4,
            ),
            decoration: BoxDecoration(
              color: widget.selected
                  ? scheme.secondaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: widget.selected ? 1.08 : 0.96,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    widget.icon,
                    size: widget.compact ? 22 : 23,
                    color: widget.selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: widget.compact
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: widget.textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              height: 1.05,
                              fontWeight: widget.selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: widget.selected
                                  ? scheme.onSecondaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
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
