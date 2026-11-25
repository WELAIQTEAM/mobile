import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitOverviewSuperset extends StatelessWidget {
  const UiKitOverviewSuperset({super.key, required this.label, required this.rows, this.onSwap, this.trailing});

  final String label;
  final Widget? trailing;
  final List<UiKitOverviewExerciseRow> rows;
  final ValueChanged<int>? onSwap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final swap = onSwap;
    final loop = Assets.uikit.iconLoop.svg(
      width: 14,
      height: 14,
      colorFilter: ColorFilter.mode(theme.accent, BlendMode.srcIn),
    );
    return UiKitGradientSurface(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.only(left: 1, top: 13, right: 1, bottom: 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  if (swap == null || rows.length < 2)
                    loop
                  else if (rows.length == 2)
                    InkWell(
                      onTap: () => swap(0),
                      child: Semantics(button: true, label: 'Swap exercises', child: loop),
                    )
                  else
                    PopupMenuButton<int>(
                      tooltip: 'Swap exercises',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onSelected: swap,
                      itemBuilder: (context) => [
                        for (var i = 0; i < rows.length - 1; i++)
                          PopupMenuItem(value: i, child: Text('${rows[i].title} ↔ ${rows[i + 1].title}')),
                      ],
                      child: loop,
                    ),
                  const SizedBox(width: 4),
                  Expanded(child: Text(label.toUpperCase(), style: theme.text.supersetTitle)),
                  ?trailing,
                ],
              ),
            ),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: theme.glassDivider),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Overview superset')
Widget uiKitOverviewSupersetPreview() => const SizedBox(
  width: 361,
  child: UiKitOverviewSuperset(
    label: 'Superset 2 · 3 rounds',
    rows: [
      UiKitOverviewExerciseRow(title: 'Cable kickback', subtitle: '12 reps / leg', badge: 'A1'),
      UiKitOverviewExerciseRow(title: 'Abductor machine', subtitle: '72 kg × 10 reps', badge: 'A2'),
    ],
  ),
);
