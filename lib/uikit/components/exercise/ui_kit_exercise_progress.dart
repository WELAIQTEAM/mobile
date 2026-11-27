import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/chart/ui_kit_progress_chart.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Exercise summary with a compact history and optional change indicator.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitExerciseProgress extends StatelessWidget {
  const UiKitExerciseProgress({
    super.key,
    required this.title,
    required this.subtitle,
    required this.values,
    this.image,
    this.changeLabel,
    this.isNegative = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final List<double> values;
  final ImageProvider? image;
  final String? changeLabel;
  final bool isNegative;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitExerciseItem(
      title: title,
      subtitle: subtitle,
      subtitleStyle: theme.type.bodySmall.secondary,
      image: image,
      imageSize: 68,
      onTap: onTap,
      trailing: SizedBox(
        width: 104,
        height: 68,
        child: Stack(
          children: [
            Positioned(left: 0, right: 0, top: 23, height: 41, child: UiKitSparkline(values: values, showGrid: true)),
            if (changeLabel != null)
              Positioned(
                left: 0,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isNegative ? theme.colors.bgError : theme.colors.bgControl,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(changeLabel!, style: isNegative ? theme.type.caption.error : theme.type.caption.success),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Exercise progress')
Widget uiKitExerciseProgressPreview() => UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitExerciseProgress(
      title: 'Bench Press',
      subtitle: '60kg → 70kg',
      image: AssetImage(Assets.workout.benchPress.path),
      values: const [3, 5, 7, 9],
      changeLabel: '+10kg',
    ),
  ),
);

@Preview(name: 'Exercise progress without gain')
Widget uiKitExerciseProgressDeclinePreview() => const UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitExerciseProgress(title: 'Bench Press', subtitle: '70kg → 60kg', values: [9, 7, 6, 3]),
  ),
);
