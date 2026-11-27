import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSummaryCardShimmer extends StatelessWidget {
  const UiKitSummaryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: UiKitTheme.of(context).colors.bgSecondary,
      borderRadius: BorderRadius.circular(12),
    ),
    child: UiKitShimmer(
      child: UiKitSummaryCard(
        backgroundColor: UiKitTheme.of(context).transparent,
        isPlaceholder: true,
        title: 'Тренировка',
        subtitle: 'Пн',
        chips: const ['4 упражнения'],
        images: [
          Assets.workout.benchPress.provider(),
          Assets.workout.benchPress.provider(),
          Assets.workout.benchPress.provider(),
        ],
        items: const ['Первое упражнение', 'Второе упражнение', 'Третье упражнение', 'Четвёртое упражнение'],
        footer: 'Ещё 4',
      ),
    ),
  );
}

@Preview(name: 'Workout card shimmer')
Widget uiKitSummaryCardShimmerPreview() => const SizedBox(width: 361, child: UiKitSummaryCardShimmer());
