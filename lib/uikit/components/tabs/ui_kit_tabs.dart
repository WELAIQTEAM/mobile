import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A controlled, equally spaced single-selection tab strip.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitTabs<T> extends StatelessWidget {
  const UiKitTabs({super.key, required this.items, required this.selected, required this.onSelected});

  final Map<T, String> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: theme.tabSurface,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(children: [
            for (final item in items.entries)
              Expanded(
                child: Semantics(
                  selected: item.key == selected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => onSelected(item.key),
                    child: Center(
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: item.key == selected
                              ? LinearGradient(begin: const Alignment(-1, -.22), end: const Alignment(1, .22), colors: [theme.background.withValues(alpha: .72), theme.accent.withValues(alpha: .72)])
                              : null,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Text(item.value, textAlign: TextAlign.center, style: theme.text.s12.w400.primary, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

@Preview(name: 'Tabs')
Widget uiKitTabsPreview() => ColoredBox(
  color: UiKitColors.ink950,
  child: SizedBox(width: 360, child: UiKitTabs<int>(items: const {0: 'Week', 1: 'Month', 2: '3 months', 3: 'All time'}, selected: 1, onSelected: (_) {})),
);
