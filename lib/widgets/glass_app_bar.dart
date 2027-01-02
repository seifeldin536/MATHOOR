import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// خلفية زجاج مغبّش للبار العلوي: المحتوى بيعدي من وراها.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.55),
            border: Border(
              bottom: BorderSide(
                color: scheme.onSurface.withValues(alpha: 0.10),
                width: 0.8,
              ),
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// بار علوي زجاجي للقوايم، بعنوان كبير بيصغر مع السكرول.
class GlassSliverAppBar extends StatelessWidget {
  const GlassSliverAppBar({
    super.key,
    required this.title,
    this.actions,
    this.expandedHeight = 112,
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
