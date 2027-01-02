import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../services/quran_service.dart';
import '../widgets/expressive_widgets.dart';
import 'surah_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Surah>> _surahsFuture;
  String _query = '';
  String _filter = 'all'; // all | meccan | medinan

  @override
  void initState() {
    super.initState();
    _surahsFuture = QuranService.loadSurahs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSurah(Surah surah, {int? initialAyah}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          surah: surah,
          appState: widget.appState,
          initialAyah: initialAyah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bookmark = widget.appState.lastRead;

    return FutureBuilder<List<Surah>>(
      future: _surahsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: scheme.error,
                  ),
                  const SizedBox(height: 12),
                  const Text('تعذر تحميل بيانات القرآن الكريم'),
                ],
              ),
            ),
          );
        }

        final allSurahs = snapshot.data!;
        final normalizedQuery = Surah.normalizeArabic(_query);

        final filtered = allSurahs.where((surah) {
          if (_filter == 'meccan' && !surah.isMeccan) return false;
          if (_filter == 'medinan' && surah.isMeccan) return false;
          if (normalizedQuery.isEmpty) return true;
          return surah.searchableName.contains(normalizedQuery) ||
              surah.englishName.toLowerCase().contains(normalizedQuery) ||
              surah.number.toString() == _query.trim();
        }).toList();

        return CustomScrollView(
          slivers: [
            GlassSliverAppBar(
              title: const Text('القرآن الكريم'),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Chip(
                    avatar: const Icon(Icons.offline_pin_rounded, size: 16),
                    label: const Text('بدون إنترنت'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              sliver: SliverList.list(
                children: [
                  if (bookmark != null) ...[
                    ExpressivePressable(
                      onTap: () {
                        final surah = allSurahs.firstWhere(
                          (s) => s.number == bookmark.surahNumber,
                          orElse: () => allSurahs.first,
                        );
                        _openSurah(surah, initialAyah: bookmark.ayahNumber);
                      },
                      child: Card(
                        color: scheme.primaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: IslamicPatternBackdrop(
                          color: scheme.onPrimaryContainer
                              .withValues(alpha: 0.08),
                          child: InkWell(
                            onTap: () {
                              final surah = allSurahs.firstWhere(
                                (s) => s.number == bookmark.surahNumber,
                                orElse: () => allSurahs.first,
                              );
                              _openSurah(surah,
                                  initialAyah: bookmark.ayahNumber);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.bookmark_rounded,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'آخر موضع قراءة: ${bookmark.surahName} — آية ${bookmark.ayahNumber}',
                                      style: textTheme.titleSmall?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 15,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم السورة أو رقمها...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('الكل (114)'),
                        selected: _filter == 'all',
                        onSelected: (_) => setState(() => _filter = 'all'),
                      ),
                      ChoiceChip(
                        label: const Text('مكية'),
                        selected: _filter == 'meccan',
                        onSelected: (_) => setState(() => _filter = 'meccan'),
                      ),
                      ChoiceChip(
                        label: const Text('مدنية'),
                        selected: _filter == 'medinan',
                        onSelected: (_) => setState(() => _filter = 'medinan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('لا توجد سور مطابقة للبحث')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final surah = filtered[index];
                    final isBookmarked = bookmark?.surahNumber == surah.number;
                    return ExpressivePressable(
                      onTap: () => _openSurah(surah),
                      pressedScale: 0.975,
                      child: Card(
                        color: isBookmarked
                            ? scheme.secondaryContainer.withValues(alpha: 0.48)
                            : scheme.surfaceContainerLow,
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          onTap: () => _openSurah(surah),
                          leading: ScallopedBadge(
                            size: 46,
                            lobes: 8,
                            depth: 0.1,
                            color: isBookmarked
                                ? scheme.primary
                                : scheme.primaryContainer,
                            child: Text(
                              '${surah.number}',
                              style: textTheme.labelLarge?.copyWith(
                                color: isBookmarked
                                    ? scheme.onPrimary
                                    : scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text(
                            surah.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${surah.revelationLabel} • ${surah.numberOfAyahs} آية • الجزء ${surah.juz}',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: isBookmarked
                              ? Icon(
                                  Icons.bookmark_rounded,
                                  color: scheme.primary,
                                )
                              : Text(
                                  surah.englishName,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
