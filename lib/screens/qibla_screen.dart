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

          final String message;
          if (snapshot.hasError) {
            message = 'البوصلة مش متاحة على الجهاز ده';
          } else if (diff == null) {
            message = 'جاري قراءة الحساس...';
          } else if (aligned) {
            message = 'أنت في اتجاه القبلة';
          } else {
            message = diff > 0 ? 'لف ناحية اليمين' : 'لف ناحية الشمال';
          }

          return SafeArea(
            child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    message,
                    style: textTheme.titleLarge?.copyWith(
                      color: aligned ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox.square(
                    dimension: 300,
                    child: CustomPaint(
                      painter: _CompassPainter(
                        heading: heading ?? 0,
                        qibla: qibla,
                        aligned: aligned,
                        scheme: scheme,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'القبلة ${qibla.round()}° من الشمال • ${city.name}',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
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
            ),
          ),
          );
        },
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
  });

  final double heading;
  final double qibla;
  final bool aligned;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    Offset at(double degrees, double r) {
      final a = (degrees - heading - 90) * math.pi / 180;
      return center + Offset(math.cos(a), math.sin(a)) * r;
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = scheme.surfaceContainerHigh,
    );
    for (var d = 0; d < 360; d += 15) {
      canvas.drawLine(
        at(d.toDouble(), radius - (d % 90 == 0 ? 18 : 10)),
        at(d.toDouble(), radius - 4),
        Paint()
          ..color = scheme.outline
          ..strokeWidth = d % 90 == 0 ? 3 : 1,
      );
    }

    const labels = {0: 'ش', 90: 'ق', 180: 'ج', 270: 'غ'};
    for (final entry in labels.entries) {
      final painter = TextPainter(
        text: TextSpan(
          text: entry.value,
          style: TextStyle(
            color: entry.key == 0 ? scheme.error : scheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      painter.paint(
        canvas,
        at(entry.key.toDouble(), radius - 36) -
            Offset(painter.width / 2, painter.height / 2),
      );
    }

    final color = aligned ? scheme.primary : scheme.tertiary;
    final tip = at(qibla, radius - 58);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    // الكعبة في آخر المؤشر
    canvas.drawRect(
      Rect.fromCenter(center: tip, width: 24, height: 24),
      Paint()..color = color,
    );
    canvas.drawCircle(center, 7, Paint()..color = color);
    // علامة أعلى الموبايل
    canvas.drawCircle(
      center - Offset(0, radius + 10),
      6,
      Paint()..color = scheme.primary,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.heading != heading ||
      old.aligned != aligned ||
      old.scheme != scheme;
}
