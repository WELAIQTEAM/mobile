import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<WorkoutPromptChoice?> showWorkoutLeaveSheet(BuildContext context, String elapsed, Stream<String> ticks) {
  final theme = UiKitTheme.of(context);
  return showUiKitModalBottomSheet<WorkoutPromptChoice>(
    context: context,
    backgroundColor: theme.transparent,
    barrierColor: theme.colors.bgOverlay,
    barrierBlurSigma: 4,
    opaqueSheetInsets: theme.colors.bgSecondary.a == 1 ? UiKitBottomSheet.confirmationOpaqueInsets : null,
    isScrollControlled: true,
    waitForDismissal: true,
    builder: (context) => WorkoutLeaveSheet(elapsed: elapsed, ticks: ticks, onChoice: Navigator.of(context).pop),
  );
}

class WorkoutLeaveSheet extends StatelessWidget {
  const WorkoutLeaveSheet({super.key, required this.elapsed, required this.ticks, required this.onChoice});

  final String elapsed;
  final Stream<String> ticks;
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
          StreamBuilder<String>(
            stream: ticks,
            initialData: elapsed,
            builder: (_, snapshot) => Text(
              'IN PROGRESS · ${snapshot.data ?? elapsed}',
              textAlign: TextAlign.center,
              style: theme.type.overline.accent,
            ),
          ),
          const SizedBox(height: 12),
          Text('LEAVE WORKOUT?', textAlign: TextAlign.center, style: theme.type.h2.main),
          const SizedBox(height: 40),
          UiKitButton(label: 'Leave for now', onPressed: () => onChoice(WorkoutPromptChoice.confirm)),
          const SizedBox(height: 12),
          UiKitButton(
            label: 'Keep training',
            variant: UiKitButtonVariant.secondary,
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

@Preview(name: 'Leave active workout')
Widget workoutLeavePreview() => WorkoutLeaveSheet(elapsed: '0:12', ticks: const Stream.empty(), onChoice: (_) {});
