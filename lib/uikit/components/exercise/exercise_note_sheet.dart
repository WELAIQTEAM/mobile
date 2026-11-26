import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<String?> editJournalNote(
  BuildContext context, {
  required String initial,
  required String label,
  ImageProvider? image,
}) => showUiKitModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: WorkoutColors.sheetBarrier,
  barrierBlurSigma: 4,
  builder: (_) => ExerciseNoteSheet(initial: initial, label: label, image: image),
);

class ExerciseNoteSheet extends StatefulWidget {
  const ExerciseNoteSheet({super.key, required this.initial, required this.label, this.image});
  final String initial, label;
  final ImageProvider? image;
  @override
  State<ExerciseNoteSheet> createState() => _ExerciseNoteSheetState();
}

class _ExerciseNoteSheetState extends State<ExerciseNoteSheet> {
  late String text = widget.initial;
  @override
  Widget build(BuildContext context) {
    final value = text.trim();
    final editing = widget.initial.trim().isNotEmpty;
    final clearing = editing && value.isEmpty;
    return Padding(
      padding: EdgeInsets.only(left: 8, right: 8, bottom: 8 + MediaQuery.viewInsetsOf(context).bottom),
      child: UiKitBottomSheetSurface(
        color: WorkoutColors.actionSheet,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const UiKitBottomSheetHandle(spacing: 16),
                UiKitSheetExerciseHeader(
                  title: editing ? 'Edit note' : 'Add note',
                  label: widget.label,
                  description: 'Shows every time you do this exercise',
                  image: widget.image,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: widget.initial,
                  autofocus: true,
                  maxLength: 140,
                  maxLines: 3,
                  minLines: 3,
                  textInputAction: TextInputAction.done,
                  cursorColor: WorkoutColors.accent,
                  style: WorkoutText.noteInput,
                  decoration: InputDecoration(
                    hintText: 'e.g. seat on 4, use straps, neutral grip',
                    hintStyle: WorkoutText.noteHint,
                    counterText: '${text.characters.length} / 140',
                    counterStyle: WorkoutText.skippedRounds,
                    filled: true,
                    fillColor: WorkoutColors.white.withValues(alpha: .04),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: WorkoutColors.chipBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: WorkoutColors.accent),
                    ),
                  ),
                  onChanged: (v) => setState(() => text = v),
                ),
                const SizedBox(height: 16),
                WorkoutActionButton(
                  label: clearing ? 'Delete note' : 'Save note',
                  onPressed: value != widget.initial.trim() && value.characters.length <= 140
                      ? () => Navigator.pop(context, value)
                      : null,
                ),
                if (editing && !clearing)
                  TextButton(
                    onPressed: () => Navigator.pop(context, ''),
                    child: Text('Delete note', style: WorkoutText.destructiveAction),
                  ),
                const SizedBox(height: 21),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Add exercise note')
Widget exerciseNotePreview() => const ExerciseNoteSheet(initial: '', label: 'Superset 1 · A1');
