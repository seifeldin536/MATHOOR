import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/duas_data.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  String _selectedCategory = kDuaCategories.first;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final normalizedQuery = Surah.normalizeArabic(_query);

    final filtered = kDuasList.where((dua) {
      if (_selectedCategory == 'المفضلة') {
        if (!widget.appState.isDuaFavorite(dua.id)) return false;
      } else if (_selectedCategory != 'الكل' &&
          dua.category != _selectedCategory) {
        return false;
      }

      if (normalizedQuery.isEmpty) return true;
      return Surah.normalizeArabic(dua.title).contains(normalizedQuery) ||
          Surah.normalizeArabic(dua.text).contains(normalizedQuery) ||
          Surah.normalizeArabic(dua.source).contains(normalizedQuery);
    }).toList();

    return CustomScrollView(
      slivers: [
        const GlassSliverAppBar(
          title: Text('الأدعية المأثورة'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          sliver: SliverList.list(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'ابحث في الأدعية...',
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
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kDuaCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = kDuaCategories[index];
                    return ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border_rounded,
                      size: 48, color: scheme.onSurfaceVariant),
                  const SizedBox(height: 10),
                  Text(
                    _selectedCategory == 'المفضلة'
                        ? 'لم تضف أي دعاء إلى المفضلة بعد'
                        : 'لا توجد أدعية مطابقة للبحث',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final dua = filtered[index];
                final isFav = widget.appState.isDuaFavorite(dua.id);
                return Card(
                  color: scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                dua.category,
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                dua.title,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          dua.text,
                          style: AppTheme.quranTextStyle(
                            context,
                            fontSize: 22,
                            height: 1.9,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                dua.source,
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'نسخ الدعاء',
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text: '${dua.text}\n(${dua.source})',
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('تم نسخ الدعاء')),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 20),
                            ),
                            IconButton(
                              tooltip: isFav
                                  ? 'إزالة من المفضلة'
                                  : 'إضافة إلى المفضلة',
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                widget.appState.toggleFavoriteDua(dua.id);
                              },
                              icon: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFav
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
