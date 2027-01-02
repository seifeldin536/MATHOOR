import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// تغبيش متدرّج للبار العلوي: بيدوب في المحتوى من غير خط.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        // طبقات فوق بعض: التغبيش بيزيد كل ما نطلع لفوق
        for (final (part, sigma) in const [
          (1.0, 1.5),
          (0.88, 3.0),
          (0.74, 5.0),
          (0.6, 8.0),
          (0.45, 10.0),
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
                color.withValues(alpha: 0.85),
                color.withValues(alpha: 0.65),
                color.withValues(alpha: 0),
              ],
              stops: const [0, 0.65, 1],
            ),
          ),
        ),
      ],
    );
  }
}

/// بار علوي زجاجي للقوايم، بعنوان كبير بيصغر مع السكرول.
class GlassSliverAppBar extends StatelessWidget {
  const GlassSliverAppBar({
    super.key,
    required this.title,
    this.actions,
    this.expandedHeight = 96,
  });

  final Widget title;
  final List<Widget>? actions;
  final double expandedHeight;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge!;
    return SliverAppBar(
      pinned: true,
      expandedHeight: expandedHeight,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: actions,
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          const GlassBackground(),
          FlexibleSpaceBar(
            centerTitle: false,
            expandedTitleScale: 1.3,
            titlePadding: const EdgeInsetsDirectional.only(
              start: 16,
              bottom: 8,
            ),
            title: DefaultTextStyle(
              style: style.copyWith(fontWeight: FontWeight.w700),
              child: title,
            ),
          ),
        ],
      ),
    );
  }
}
