import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.saveBookmark(
        surahNumber: widget.surah.number,
        ayahNumber: widget.initialAyah ?? 1,
        surahName: widget.surah.name,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
                    'حجم خط القرآن (${size.round()})',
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
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.bookmark_add_rounded),
                  title: const Text('حفظ كآخر موضع قراءة'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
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
                  leading: const Icon(Icons.copy_rounded),
                  title: const Text('نسخ نص الآية'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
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

  String _toArabicDigits(int value) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value
        .toString()
        .split('')
        .map((ch) => digits[int.parse(ch)])
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final fontSize = widget.appState.quranFontSize;
        final bookmark = widget.appState.lastRead;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
            actions: [
              IconButton(
                tooltip: 'حجم الخط',
                onPressed: _showFontSheet,
                icon: const Icon(Icons.text_fields_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.surah.name,
                      style: AppTheme.quranTextStyle(
                        context,
                        fontSize: 28,
                        height: 1.5,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    if (widget.surah.hasSeparateBasmala) ...[
                      const SizedBox(height: 6),
                      Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        textAlign: TextAlign.center,
                        style: AppTheme.quranTextStyle(
                          context,
                          fontSize: fontSize.clamp(22, 30),
                          height: 1.7,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'اضغط على أي آية لحفظ علامة القراءة أو نسخها',
                  textAlign: TextAlign.center,
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...widget.surah.ayahs.map((ayah) {
                final isMarked = bookmark?.surahNumber == widget.surah.number &&
                    bookmark?.ayahNumber == ayah.numberInSurah;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: isMarked
                        ? scheme.secondaryContainer.withValues(alpha: 0.55)
                        : scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _showAyahActions(ayah),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${ayah.text}  ﴿${_toArabicDigits(ayah.numberInSurah)}﴾',
                              textAlign: TextAlign.justify,
                              style: AppTheme.quranTextStyle(
                                context,
                                fontSize: fontSize,
                                height: 2.05,
                              ),
                            ),
                            if (isMarked) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.bookmark_rounded,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'آخر موضع قراءة محفوظ',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
