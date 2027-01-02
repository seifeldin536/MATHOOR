import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// تغبيش متدرّج من فوق، من غير حواف ولا خط.
class FrostedFade extends StatelessWidget {
  const FrostedFade({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        // طبقات فوق بعض: كل ما نطلع لفوق التغبيش يزيد
        for (final (part, sigma) in const [
          (1.0, 2.0),
          (0.85, 4.0),
          (0.7, 7.0),
          (0.5, 10.0),
        ])
          Align(
            alignment: Alignment.topCenter,
            child: FractionallySizedBox(
              widthFactor: 1,
              heightFactor: part,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.9),
                color.withValues(alpha: 0.6),
                color.withValues(alpha: 0),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
      ],
    );
  }
}
