import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitMetricStrip extends StatelessWidget {
  const UiKitMetricStrip({super.key, required this.items, this.plain = false});
  final bool plain;
  final List<(String, String)> items;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final row = IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, m) in items.indexed) ...[
            if (i > 0) VerticalDivider(color: t.colors.borderMain, width: 1),
            Expanded(
              child: Column(
                spacing: plain ? 0 : 2,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(m.$1, style: plain ? t.type.h2.main : t.type.h4.main),
                  ),
                  Text(m.$2, style: t.type.finePrint.secondary),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return plain
        ? row
        : UiKitPanel(
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 13), child: row),
          );
  }
}

@Preview(name: 'Lifetime stats')
Widget metricStripPreview() =>
    const UiKitMetricStrip(items: [('21', 'Workouts'), ('3 WK', 'Streak'), ('9', 'PRs'), ('42H', 'Trained')]);
