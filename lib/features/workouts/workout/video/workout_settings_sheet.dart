import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

enum WorkoutSettingsAction { rest, addExercise, leave }

Future<WorkoutSettingsAction?> showWorkoutSettingsSheet(
  BuildContext context, {
  required int restSeconds,
  required bool soundEnabled,
  required ValueChanged<bool> onSoundChanged,
}) => showUiKitModalBottomSheet<WorkoutSettingsAction>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  barrierColor: WorkoutColors.sheetBarrier,
  barrierBlurSigma: 4,
  waitForDismissal: true,
  builder: (context) => WorkoutSettingsSheet(
    restSeconds: restSeconds,
    soundEnabled: soundEnabled,
    onSoundChanged: onSoundChanged,
    onAction: Navigator.of(context).pop,
  ),
);

class WorkoutSettingsSheet extends StatefulWidget {
  const WorkoutSettingsSheet({
    super.key,
    required this.restSeconds,
    required this.soundEnabled,
    required this.onSoundChanged,
    required this.onAction,
  });
  final int restSeconds;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<WorkoutSettingsAction> onAction;

  @override
  State<WorkoutSettingsSheet> createState() => _WorkoutSettingsSheetState();
}

class _WorkoutSettingsSheetState extends State<WorkoutSettingsSheet> {
  late bool sound = widget.soundEnabled;

  @override
  Widget build(BuildContext context) {
    final seconds = widget.restSeconds;
    return UiKitBottomSheet(
      color: WorkoutColors.actionSheet,
      blurSigma: 0,
      handleSpacing: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('WORKOUT SETTINGS', style: WorkoutText.journalTitle),
          Row(
            spacing: 8,
            children: [
              _quickSetting(
                seconds == 0 ? 'Rest off' : 'Rest ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                Assets.uikit.iconActiveRest.svg(width: 20, height: 20),
                () => widget.onAction(WorkoutSettingsAction.rest),
              ),
              _quickSetting(
                sound ? 'Sound on' : 'Sound off',
                sound
                    ? Assets.uikit.iconWorkoutSound.svg(width: 20, height: 20)
                    : const Icon(Icons.volume_off_outlined, size: 20, color: WorkoutColors.white),
                () {
                  setState(() => sound = !sound);
                  widget.onSoundChanged(sound);
                },
              ),
            ],
          ),
          UiKitSheetActions<WorkoutSettingsAction>(
            onSelected: widget.onAction,
            actions: [
              UiKitSheetAction(
                value: WorkoutSettingsAction.leave,
                label: 'End without saving',
                description: 'Leave and discard this workout',
                iconAsset: Assets.uikit.iconWorkoutDiscard.path,
                destructive: true,
                enabled: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickSetting(String label, Widget icon, VoidCallback onTap) => Expanded(
    child: Material(
      color: WorkoutColors.white.withValues(alpha: .06),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            spacing: 6,
            children: [
              icon,
              Text(label, style: WorkoutText.quickSetting),
            ],
          ),
        ),
      ),
    ),
  );
}

@Preview(name: 'Workout settings')
Widget workoutSettingsPreview() =>
    WorkoutSettingsSheet(restSeconds: 135, soundEnabled: true, onSoundChanged: (_) {}, onAction: (_) {});
