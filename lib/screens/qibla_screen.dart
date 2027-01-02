import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../services/app_state.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  static const _channel = EventChannel('mathoor/compass');
  late final Stream<dynamic> _stream;
  // زاوية متصلة عشان القرص ميلفش لفة كاملة عند 360
  double _angle = 0;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    final city = widget.appState.selectedCity;
    _stream = _channel.receiveBroadcastStream({
      'lat': city.latitude,
      'lon': city.longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    final city = widget.appState.selectedCity;
    final qibla = Qibla(Coordinates(city.latitude, city.longitude)).direction;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('القبلة والبوصلة'),
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
      ),
      body: StreamBuilder<dynamic>(
        stream: _stream,
        builder: (context, snapshot) {
          final data = snapshot.data as Map<dynamic, dynamic>?;
          final heading = (data?['heading'] as num?)?.toDouble();
          final weak = ((data?['accuracy'] as num?) ?? 3) < 2;
          final diff = heading == null
              ? null
              : (qibla - heading + 540) % 360 - 180;
          final aligned = diff != null && diff.abs() <= 4;

          if (heading != null) {
            _angle += (heading - _angle + 540) % 360 - 180;
          }
          if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
          _wasAligned = aligned;

          final String message;
          final IconData icon;
          if (snapshot.hasError) {
            message = 'البوصلة مش متاحة على الجهاز ده';
            icon = Icons.sensors_off_rounded;
          } else if (diff == null) {
            message = 'جاري قراءة الحساس...';
            icon = Icons.sensors_rounded;
          } else if (aligned) {
            message = 'أنت في اتجاه القبلة';
            icon = Icons.check_circle_rounded;
          } else if (diff > 0) {
            message = 'لف ناحية اليمين';
            icon = Icons.rotate_right_rounded;
          } else {
            message = 'لف ناحية الشمال';
            icon = Icons.rotate_left_rounded;
          }
          final onStatus = aligned ? scheme.onPrimary : scheme.onSurface;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOutCubicEmphasized,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: aligned
                        ? scheme.primary
                        : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(aligned ? 40 : 24),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: onStatus, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          message,
                          style: textTheme.titleMedium?.copyWith(
                            color: onStatus,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: RepaintBoundary(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: _angle),
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          builder: (context, angle, _) => CustomPaint(
                            painter: _CompassPainter(
                              heading: angle,
                              qibla: qibla,
                              aligned: aligned,
                              scheme: scheme,
                              fontFamily: textTheme.titleLarge?.fontFamily,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: _InfoCard(
                        label: 'زاوية القبلة',
                        value: '${qibla.round()}°',
                        color: scheme.primaryContainer,
                        onColor: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoCard(
                        label: 'المدينة',
                        value: city.name,
                        color: scheme.secondaryContainer,
                        onColor: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  weak
                      ? 'دقة البوصلة ضعيفة: حرّك الموبايل على شكل رقم 8'
                      : 'امسك الموبايل مسطح وبعيد عن المعادن والمغناطيس',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: weak ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Text(label, style: textTheme.labelMedium?.copyWith(color: onColor)),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleLarge?.copyWith(
              color: onColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.heading,
    required this.qibla,
    required this.aligned,
    required this.scheme,
    required this.fontFamily,
  });

  final double heading;
  final double qibla;
  final bool aligned;
  final ColorScheme scheme;
  final String? fontFamily;

  /// شكل مموّج بأسلوب Material 3 Expressive.
  Path _cookie(Offset center, double radius, int lobes, double depth, double turn) {
    final path = Path();
    const steps = 180;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps * 2 * math.pi;
      final r = radius * (1 - depth + depth * math.cos(lobes * t));
      final p = center + Offset(math.cos(t + turn), math.sin(t + turn)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  void _text(Canvas canvas, String text, Offset at, Color color, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamily,
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final turn = -heading * math.pi / 180;
    Offset at(double degrees, double r) {
      final a = (degrees - heading - 90) * math.pi / 180;
      return center + Offset(math.cos(a), math.sin(a)) * r;
    }

    canvas.drawPath(
      _cookie(center, radius, 12, 0.035, turn),
      Paint()..color = scheme.surfaceContainerHigh,
    );
    for (var d = 0; d < 360; d += 15) {
      if (d % 90 == 0) continue;
      canvas.drawCircle(
        at(d.toDouble(), radius * 0.80),
        d % 45 == 0 ? 3.5 : 2,
        Paint()..color = scheme.outline,
      );
    }
    const labels = {0: 'ش', 90: 'ق', 180: 'ج', 270: 'غ'};
    for (final entry in labels.entries) {
      _text(
        canvas,
        entry.value,
        at(entry.key.toDouble(), radius * 0.78),
        entry.key == 0 ? scheme.error : scheme.onSurfaceVariant,
        20,
      );
    }

    final color = aligned ? scheme.primary : scheme.tertiary;
    final onColor = aligned ? scheme.onPrimary : scheme.onTertiary;
    final tip = at(qibla, radius * 0.54);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = color
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(_cookie(tip, 30, 8, 0.09, 0), Paint()..color = color);
    const mosque = Icons.mosque_rounded;
    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(mosque.codePoint),
        style: TextStyle(
          fontFamily: mosque.fontFamily,
          package: mosque.fontPackage,
          color: onColor,
          fontSize: 28,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(
      canvas,
      tip - Offset(iconPainter.width / 2, iconPainter.height / 2),
    );
    canvas.drawCircle(center, 18, Paint()..color = color);
    canvas.drawCircle(center, 7, Paint()..color = onColor);

    // علامة ثابتة لأعلى الموبايل
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - radius),
          width: 10,
          height: 28,
        ),
        const Radius.circular(5),
      ),
      Paint()..color = scheme.primary,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.heading != heading ||
      old.qibla != qibla ||
      old.aligned != aligned ||
      old.scheme != scheme;
}
