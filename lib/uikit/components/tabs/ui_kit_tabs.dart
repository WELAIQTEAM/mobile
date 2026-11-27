import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A controlled, equally spaced single-selection tab strip.
class UiKitTabs<T> extends StatelessWidget {
  const UiKitTabs({super.key, required this.items, required this.selected, required this.onSelected});

  final Map<T, String> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final radius = BorderRadius.circular(100);
    return Material(
      color: theme.colors.bgSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: theme.colors.borderMain),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          spacing: 4,
          children: [
            for (final item in items.entries)
              Expanded(
                child: Semantics(
                  selected: item.key == selected,
                  button: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      boxShadow: item.key == selected ? [theme.accentGlow] : null,
                    ),
                    child: Material(
                      color: item.key == selected ? theme.colors.bgAccent : theme.transparent,
                      borderRadius: radius,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onSelected(item.key),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 31),
                          child: Center(
                            child: Text(
                              item.value,
                              textAlign: TextAlign.center,
                              style: item.key == selected ? theme.type.caption.onAccent : theme.type.caption.main,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Tabs')
Widget uiKitTabsPreview() => UiKitPreviewBackground(
  child: SizedBox(
    width: 360,
    child: UiKitTabs<int>(
      items: const {0: 'Week', 1: 'Month', 2: '3 months', 3: 'All time'},
      selected: 1,
      onSelected: (_) {},
    ),
  ),
);
