import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// بار زجاجي عائم، بيتلم في دايرة فيها القسم الحالي وانت نازل.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.collapsed,
    required this.onExpand,
  });

  final List<({IconData icon, IconData selectedIcon, String label})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool collapsed;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const height = 64.0;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final full = constraints.maxWidth;
            return Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                width: collapsed ? height : full,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height / 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(height / 2),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(height / 2),
                        // حافة لامعة زي الزجاج
                        border: Border.all(
                          color: scheme.onSurface.withValues(alpha: 0.14),
                          width: 0.8,
                        ),
                      ),
                      child: collapsed
                          ? IconButton(
                              tooltip: items[selectedIndex].label,
                              onPressed: onExpand,
                              icon: Icon(
                                items[selectedIndex].selectedIcon,
                                size: 28,
                              ),
                            )
                          // العرض ثابت عشان الأيقونات متتعصرش أثناء الحركة
                          : OverflowBox(
                              minWidth: full,
                              maxWidth: full,
                              child: Row(
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    Expanded(child: _item(context, i)),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    final selected = i == selectedIndex;
    return Tooltip(
      message: items[i].label,
      child: Semantics(
      button: true,
      selected: selected,
      label: items[i].label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: selected
                ? scheme.onSurface.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(
            selected ? items[i].selectedIcon : items[i].icon,
            size: 27,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
    );
  }
}
