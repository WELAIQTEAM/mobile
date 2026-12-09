import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<WorkoutPromptChoice?> showWorkoutCompletionLeaveSheet(BuildContext context) =>
    showUiKitModalBottomSheet<WorkoutPromptChoice>(
      context: context,
      barrierColor: WorkoutColors.sheetBarrier,
      barrierBlurSigma: 4,
      waitForDismissal: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WorkoutCompletionLeaveSheet(
        onSave: () => Navigator.pop(context, WorkoutPromptChoice.confirm),
        onDiscard: () => Navigator.pop(context, WorkoutPromptChoice.discard),
        onCancel: () => Navigator.pop(context, WorkoutPromptChoice.cancel),
      ),
    );

class WorkoutCompletionLeaveSheet extends StatelessWidget {
  const WorkoutCompletionLeaveSheet({super.key, required this.onSave, required this.onDiscard, required this.onCancel});
  final VoidCallback onSave, onDiscard, onCancel;
  @override
  Widget build(BuildContext context) => UiKitBottomSheet(
    color: WorkoutColors.actionSheet,
    handleSpacing: 28,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('NOT SAVED YET', textAlign: TextAlign.center, style: WorkoutText.finishEyebrow),
        const SizedBox(height: 8),
        const Text('LEAVE WITHOUT SAVING?', textAlign: TextAlign.center, style: WorkoutText.sectionTitle),
        const SizedBox(height: 8),
        Text(
          'Your workout stays open until you save it. You can review and edit the log after saving.',
          textAlign: TextAlign.center,
          style: WorkoutText.finishDescription,
        ),
        const SizedBox(height: 28),
        WorkoutActionButton(label: 'Save workout', glowRadius: 24, onPressed: onSave),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onDiscard,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 52),
            foregroundColor: WorkoutColors.destructive,
            side: BorderSide(color: WorkoutColors.destructive.withValues(alpha: .22)),
            backgroundColor: WorkoutColors.destructive.withValues(alpha: .07),
          ),
          child: const Text('DISCARD WORKOUT'),
        ),
        const SizedBox(height: 12),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 38), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          onPressed: onCancel,
          child: Text('Cancel', style: WorkoutText.restCardTitle),
        ),
      ],
    ),
  );
}

@Preview(name: 'Leave workout summary')
Widget leaveWorkoutPreview() => WorkoutCompletionLeaveSheet(onSave: () {}, onDiscard: () {}, onCancel: () {});
