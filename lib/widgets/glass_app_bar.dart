import 'dart:ui' show FragmentProgram, FragmentShader, ImageFilter;

import 'package:material_ui/material_ui.dart';

/// تغبيش متدرّج للبار العلوي: بيدوب في المحتوى من غير خط.
class GlassBackground extends StatefulWidget {
  const GlassBackground({super.key});

  @override
  State<GlassBackground> createState() => _GlassBackgroundState();
}

class _GlassBackgroundState extends State<GlassBackground> {
  static FragmentProgram? _program;
  FragmentShader? _horizontal;
  FragmentShader? _vertical;

  @override
  void initState() {
    super.initState();
    if (ImageFilter.isShaderFilterSupported) _load();
  }

  Future<void> _load() async {
    final program = _program ??= await FragmentProgram.fromAsset(
      'shaders/progressive_blur.frag',
    );
    if (!mounted) return;
    setState(() {
      _horizontal = program.fragmentShader();
      _vertical = program.fragmentShader();
    });
  }

  @override
  void dispose() {
    _horizontal?.dispose();
    _vertical?.dispose();
    super.dispose();
  }

  // المكانين 0 و 1 بيملاهم Flutter بحجم الصورة
  ImageFilter _pass(FragmentShader shader, double height, double radius, Offset d) {
    shader
      ..setFloat(2, height)
      ..setFloat(3, radius)
      ..setFloat(4, d.dx)
      ..setFloat(5, d.dy);
    return ImageFilter.shader(shader);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surface;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final tint = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (final alpha in const [0.82, 0.70, 0.45, 0.16, 0.0])
              color.withValues(alpha: alpha),
          ],
          stops: const [0, 0.4, 0.65, 0.85, 1],
        ),
      ),
      child: const SizedBox.expand(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = _horizontal;
        final vertical = _vertical;
        if (horizontal == null || vertical == null) return tint;
        final height = constraints.maxHeight * ratio;
        final radius = 16 * ratio;
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.compose(
              outer: _pass(vertical, height, radius, const Offset(0, 1)),
              inner: _pass(horizontal, height, radius, const Offset(1, 0)),
            ),
            child: tint,
          ),
        );
      },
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
