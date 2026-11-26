import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<bool?> showWorkoutFinishSheet(BuildContext context, int unloggedSets) => showUiKitModalBottomSheet<bool>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: WorkoutColors.sheetBarrier,
  barrierBlurSigma: 4,
  isScrollControlled: true,
  waitForDismissal: true,
  builder: (context) => WorkoutFinishSheet(unloggedSets: unloggedSets, onChoice: Navigator.of(context).pop),
);

class WorkoutFinishSheet extends StatelessWidget {
  const WorkoutFinishSheet({super.key, required this.unloggedSets, required this.onChoice});
  final int unloggedSets;
  final ValueChanged<bool> onChoice;

  @override
  Widget build(BuildContext context) => UiKitBottomSheet(
    color: WorkoutColors.actionSheet,
    handleSpacing: 28,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$unloggedSets ${unloggedSets == 1 ? 'SET' : 'SETS'} NOT LOGGED',
          textAlign: TextAlign.center,
          style: WorkoutText.finishEyebrow,
        ),
        const SizedBox(height: 8),
        const Text('FINISH WORKOUT?', textAlign: TextAlign.center, style: WorkoutText.sectionTitle),
        const SizedBox(height: 8),
        Text(
          'Sets you didn’t log will be saved as skipped. You can still fix them on the next screen.',
          textAlign: TextAlign.center,
          style: WorkoutText.finishDescription,
        ),
        const SizedBox(height: 28),
        WorkoutActionButton(label: 'Finish workout', glowRadius: 24, onPressed: () => onChoice(true)),
        const SizedBox(height: 12),
        WorkoutActionButton(label: 'Keep training', secondary: true, onPressed: () => onChoice(false)),
      ],
    ),
  );
}

@Preview(name: 'Finish with unlogged sets')
Widget workoutFinishPreview() => WorkoutFinishSheet(unloggedSets: 2, onChoice: (_) {});
