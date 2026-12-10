import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<WorkoutPromptChoice?> showWorkoutCompletionLeaveSheet(BuildContext context, String title) =>
    showUiKitModalBottomSheet<WorkoutPromptChoice>(
      context: context,
      barrierBlurSigma: 4,
      opaqueSheetInsets: UiKitTheme.of(context).colors.bgSecondary.a == 1
          ? UiKitBottomSheet.confirmationOpaqueInsets
          : null,
      waitForDismissal: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WorkoutCompletionLeaveSheet(title: title, onChoice: Navigator.of(context).pop),
    );

class WorkoutCompletionLeaveSheet extends StatelessWidget {
  const WorkoutCompletionLeaveSheet({super.key, required this.title, required this.onChoice});
  final String title;
  final ValueChanged<WorkoutPromptChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitBottomSheet(
      confirmation: true,
      handleSpacing: 12,
      bottomPadding: 41,
      boundedBlur: true,
      blurSigma: theme.colors.bgSecondary.a == 1 ? 0 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title.toUpperCase(), textAlign: TextAlign.center, style: theme.type.overline.accent),
          const SizedBox(height: 12),
          Text('DISCARD WORKOUT?', textAlign: TextAlign.center, style: theme.type.h2.main),
          const SizedBox(height: 12),
          Text(
            'Your sets, weights and time from this session will be deleted. This can’t be undone.',
            textAlign: TextAlign.center,
            style: theme.type.bodySmall.secondary,
          ),
          const SizedBox(height: 44),
          UiKitButton(label: 'Keep workout', onPressed: () => onChoice(WorkoutPromptChoice.cancel)),
          const SizedBox(height: 12),
          Material(
            color: theme.colors.bgError,
            shape: StadiumBorder(side: BorderSide(color: theme.colors.borderError)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChoice(WorkoutPromptChoice.discard),
              child: SizedBox(
                height: 52,
                child: Center(child: Text('DISCARD WORKOUT', style: theme.type.h4.error)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Discard completed workout')
Widget leaveWorkoutPreview() => WorkoutCompletionLeaveSheet(title: 'Legs & glutes', onChoice: (_) {});
