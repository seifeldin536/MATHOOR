import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../services/quran_service.dart';
import '../services/tafsir_service.dart';
import '../theme/app_theme.dart';
import '../widgets/expressive_widgets.dart';
import '../widgets/glass_app_bar.dart';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surah,
    required this.appState,
    this.initialAyah,
  });

  final Surah surah;
  final AppState appState;
  final int? initialAyah;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<TapGestureRecognizer> _recognizers = [];
  late final PageController _pageController;
  bool _flip = true;

  Future<void> _loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _flip = prefs.getBool('mushaf_flip') ?? true);
    }
  }

  Future<void> _toggleMode() async {
    setState(() => _flip = !_flip);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mushaf_flip', _flip);
  }
  late final List<({int page, int juz, List<Ayah> ayahs})> _mushafPages;

  @override
  void initState() {
    super.initState();
    _mushafPages = _groupAyahsByPage(widget.surah.ayahs);
    final first = _mushafPages.indexWhere(
      (p) => p.ayahs.any((a) => a.numberInSurah == widget.initialAyah),
    );
    _pageController = PageController(initialPage: first < 0 ? 0 : first);
    _loadMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.saveBookmark(
        surahNumber: widget.surah.number,
        ayahNumber: widget.initialAyah ?? 1,
        surahName: widget.surah.name,
      );
    });
  }

  List<({int page, int juz, List<Ayah> ayahs})> _groupAyahsByPage(
    List<Ayah> ayahs,
  ) {
    final grouped = <int, List<Ayah>>{};
    for (final ayah in ayahs) {
      grouped.putIfAbsent(ayah.page, () => []).add(ayah);
    }
    final pages = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return pages
        .map(
          (e) => (
            page: e.key,
            juz: e.value.first.juz,
            ayahs: e.value,
          ),
        )
        .toList(growable: false);
  }

  void _clearRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clearRecognizers();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _showFontSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final size = widget.appState.quranFontSize;
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'حجم خط المصحف (${size.round()})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Slider(
                    value: size,
                    min: 18,
                    max: 40,
                    divisions: 22,
                    label: '${size.round()}',
                    onChanged: widget.appState.setQuranFontSize,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      style: AppTheme.quranTextStyle(context, fontSize: size),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAyahActions(Ayah ayah) {
    final scheme = Theme.of(context).colorScheme;
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${widget.surah.name} — آية ${ayah.numberInSurah}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  ayah.text,
                  style: AppTheme.quranTextStyle(context, fontSize: 21),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.bookmark_add_rounded),
                  title: const Text('حفظ كآخر موضع قراءة'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(this.context);
                    Navigator.pop(context);
                    await widget.appState.saveBookmark(
                      surahNumber: widget.surah.number,
                      ayahNumber: ayah.numberInSurah,
                      surahName: widget.surah.name,
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم حفظ العلامة عند ${widget.surah.name} — آية ${ayah.numberInSurah}',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_rounded),
                  title: const Text('تفسير الآية'),
                  onTap: () {
                    Navigator.pop(context);
                    showTafsir(this.context, widget.surah, ayah.numberInSurah);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.copy_rounded),
                  title: const Text('نسخ نص الآية'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  onTap: () {
                    final messenger = ScaffoldMessenger.of(this.context);
                    Navigator.pop(context);
                    Clipboard.setData(
                      ClipboardData(
                        text:
                            '﴿${ayah.text}﴾ [${widget.surah.name}: ${ayah.numberInSurah}]',
                      ),
                    );
                    messenger.showSnackBar(
                      const SnackBar(content: Text('تم نسخ الآية')),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAdjacentSurah(int targetNumber) async {
    if (targetNumber < 1 || targetNumber > 114) return;
    final nextSurah = await QuranService.getSurahByNumber(targetNumber);
    if (!mounted || nextSurah == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          surah: nextSurah,
          appState: widget.appState,
        ),
      ),
    );
  }

  String _toArabicDigits(int value) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value
        .toString()
        .split('')
        .map((ch) => digits[int.parse(ch)])
        .join();
  }

  TextSpan _buildPageSpan({
    required BuildContext context,
    required List<Ayah> ayahs,
    required double fontSize,
    required QuranBookmark? bookmark,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final children = <InlineSpan>[];

    for (final ayah in ayahs) {
      final isMarked = bookmark?.surahNumber == widget.surah.number &&
          bookmark?.ayahNumber == ayah.numberInSurah;
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _showAyahActions(ayah);
      _recognizers.add(recognizer);

      children.add(
        TextSpan(
          text: '${ayah.text} ',
          recognizer: recognizer,
          style: AppTheme.quranTextStyle(
            context,
            fontSize: fontSize,
            height: 2.15,
            fontWeight: FontWeight.w700,
            backgroundColor: isMarked
                ? scheme.primaryContainer.withValues(alpha: 0.72)
                : null,
            color: isMarked ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      );
      children.add(
        TextSpan(
          text: '﴿${_toArabicDigits(ayah.numberInSurah)}﴾ ',
          recognizer: recognizer,
          style: AppTheme.quranTextStyle(
            context,
            fontSize: fontSize * 0.84,
            height: 2.15,
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
        ),
      );
    }

    return TextSpan(children: children);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAmoled = isDark && widget.appState.useAmoled;

    // Harmonized subtle Mushaf page surface
    final mushafPageColor = isAmoled
        ? const Color(0xFF070908)
        : isDark
            ? scheme.surfaceContainerLow
            : Color.alphaBlend(
                scheme.primaryContainer.withValues(alpha: 0.16),
                const Color(0xFFFDFBF6),
              );

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        _clearRecognizers();
        final fontSize = widget.appState.quranFontSize;
        final bookmark = widget.appState.lastRead;

        Widget buildPage(int pageIndex) {
                final pageData = _mushafPages[pageIndex];
                final isFirstPage = pageIndex == 0;

          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Page top metadata header (just like a real Mushaf)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer
                                      .withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'الجزء ${_toArabicDigits(pageData.juz)}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                widget.surah.name,
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (isFirstPage) ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: IslamicPatternBackdrop(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer
                                        .withValues(alpha: isAmoled ? 0.65 : 0.9),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: scheme.primary
                                          .withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        widget.surah.name,
                                        textAlign: TextAlign.center,
                                        style: AppTheme.quranTextStyle(
                                          context,
                                          fontSize: 27,
                                          height: 1.45,
                                          fontWeight: FontWeight.w700,
                                          color: scheme.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${widget.surah.revelationLabel} • ${_toArabicDigits(widget.surah.numberOfAyahs)} آية',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: scheme.onPrimaryContainer
                                              .withValues(alpha: 0.78),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (widget.surah.hasSeparateBasmala) ...[
                              const SizedBox(height: 12),
                              Text(
                                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                                textAlign: TextAlign.center,
                                style: AppTheme.quranTextStyle(
                                  context,
                                  fontSize: fontSize.clamp(22, 30),
                                  height: 1.65,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 12),
                          // Continuous flowing justified Mushaf text block
                          RichText(
                            textAlign: TextAlign.justify,
                            textDirection: TextDirection.rtl,
                            text: _buildPageSpan(
                              context: context,
                              ayahs: pageData.ayahs,
                              fontSize: fontSize,
                              bookmark: bookmark,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Mushaf page footer number inside subtle scalloped badge
                          Center(
                            child: ScallopedBadge(
                              size: 38,
                              color: scheme.primaryContainer
                                  .withValues(alpha: 0.6),
                              lobes: 8,
                              depth: 0.09,
                              child: Text(
                                _toArabicDigits(pageData.page),
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                if (pageIndex == _mushafPages.length - 1) ...[
                  const SizedBox(height: 16),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (widget.surah.number > 1)
                    Expanded(
                      child: ExpressivePressable(
                        onTap: () => _openAdjacentSurah(widget.surah.number - 1),
                        child: FilledButton.tonalIcon(
                          onPressed: () =>
                              _openAdjacentSurah(widget.surah.number - 1),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('السورة السابقة'),
                        ),
                      ),
                    ),
                  if (widget.surah.number > 1 && widget.surah.number < 114)
                    const SizedBox(width: 12),
                  if (widget.surah.number < 114)
                    Expanded(
                      child: ExpressivePressable(
                        onTap: () => _openAdjacentSurah(widget.surah.number + 1),
                        child: FilledButton.icon(
                          onPressed: () =>
                              _openAdjacentSurah(widget.surah.number + 1),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('السورة التالية'),
                        ),
                      ),
                    ),
                ],
              ),
                ],
              ],
            ),
          );
        }

        return Scaffold(
          // المحتوى بيعدي من ورا البار عشان يبان البلور
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
            centerTitle: true,
            // العنوان في كبسولة عائمة
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: scheme.onSurface.withValues(alpha: 0.14),
                  width: 0.8,
                ),
              ),
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.surah.name),
                Text(
                  '${widget.surah.revelationLabel} • ${widget.surah.numberOfAyahs} آية • الجزء ${widget.surah.juz}',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            ),
            actions: [
              IconButton(
                tooltip: _flip ? 'عرض بالسكرول' : 'عرض بالتقليب',
                onPressed: _toggleMode,
                icon: Icon(
                  _flip ? Icons.swap_vert_rounded : Icons.auto_stories_rounded,
                ),
              ),
              IconButton(
                tooltip: 'حجم الخط',
                onPressed: _showFontSheet,
                icon: const Icon(Icons.text_fields_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: _flip
                ? PageView.builder(
                    controller: _pageController,
                    itemCount: _mushafPages.length,
                    itemBuilder: (context, i) => AnimatedBuilder(
                      animation: _pageController,
                      child: ColoredBox(
                        color: mushafPageColor,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(
                            top: MediaQuery.paddingOf(context).top,
                          ),
                          child: buildPage(i),
                        ),
                      ),
                      builder: (context, child) {
                        final ready = _pageController.position.haveDimensions;
                        final current = ready
                            ? _pageController.page!
                            : _pageController.initialPage.toDouble();
                        final pos = (current - i).clamp(-1.0, 1.0);
                        return Transform(
                          alignment: pos > 0
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(-pos * 1.2),
                          child: DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(
                                alpha: pos.abs() * 0.35,
                              ),
                            ),
                            child: child,
                          ),
                        );
                      },
                    ),
                  )
                : ListView(
                    controller: _scrollController,
                    children: [
                      for (var i = 0; i < _mushafPages.length; i++)
                        ColoredBox(color: mushafPageColor, child: buildPage(i)),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
