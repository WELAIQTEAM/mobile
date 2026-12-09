import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<WorkoutPromptChoice?> showWorkoutFinishSheet(BuildContext context, int unloggedSets) {
  final theme = UiKitTheme.of(context);
  return showUiKitModalBottomSheet<WorkoutPromptChoice>(
    context: context,
    backgroundColor: theme.transparent,
    barrierColor: theme.colors.bgOverlay,
    barrierBlurSigma: 4,
    opaqueSheetInsets: theme.colors.bgSecondary.a == 1 ? UiKitBottomSheet.confirmationOpaqueInsets : null,
    isScrollControlled: true,
    waitForDismissal: true,
    builder: (context) => WorkoutFinishSheet(unloggedSets: unloggedSets, onChoice: Navigator.of(context).pop),
  );
}

class WorkoutFinishSheet extends StatelessWidget {
  const WorkoutFinishSheet({super.key, required this.unloggedSets, required this.onChoice});
  final int unloggedSets;
  final ValueChanged<WorkoutPromptChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitBottomSheet(
      confirmation: true,
      boundedBlur: true,
      blurSigma: theme.colors.bgSecondary.a == 1 ? 0 : null,
      handleSpacing: 12,
      bottomPadding: 41,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$unloggedSets ${unloggedSets == 1 ? 'SET' : 'SETS'} NOT LOGGED',
            textAlign: TextAlign.center,
            style: theme.type.overline.accent,
          ),
          const SizedBox(height: 12),
          Text('FINISH WORKOUT?', textAlign: TextAlign.center, style: theme.type.h2.main),
          const SizedBox(height: 12),
          Text(
            'Sets you didn’t log will be saved as skipped. You can still fix them on the next screen.',
            textAlign: TextAlign.center,
            style: theme.type.bodySmall.secondary,
          ),
          const SizedBox(height: 44),
          WorkoutActionButton(label: 'Finish workout', onPressed: () => onChoice(WorkoutPromptChoice.confirm)),
          const SizedBox(height: 12),
          WorkoutActionButton(
            label: 'Keep training',
            secondary: true,
            boundedBlur: true,
            onPressed: () => onChoice(WorkoutPromptChoice.cancel),
          ),
          const SizedBox(height: 12),
          UiKitButton(
            label: 'Discard workout',
            variant: UiKitButtonVariant.text,
            labelStyle: theme.type.h4.error,
            retainAppearanceWhenDisabled: true,
            onPressed: () => onChoice(WorkoutPromptChoice.discard),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Finish with unlogged sets')
Widget workoutFinishPreview() => WorkoutFinishSheet(unloggedSets: 2, onChoice: (_) {});
