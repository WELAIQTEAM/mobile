import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
  backgroundColor: UiKitTheme.of(context).transparent,
  barrierColor: UiKitTheme.of(context).colors.bgOverlay,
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
    final theme = UiKitTheme.of(context);
    final value = text.trim();
    final editing = widget.initial.trim().isNotEmpty;
    final clearing = editing && value.isEmpty;
    return Padding(
      padding: EdgeInsets.only(left: 8, right: 8, bottom: 8 + MediaQuery.viewInsetsOf(context).bottom),
      child: UiKitBottomSheetSurface(
        color: theme.colors.bgSecondary,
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
                  cursorColor: theme.colors.textAccent,
                  style: theme.type.body.main,
                  decoration: InputDecoration(
                    hintText: 'e.g. seat on 4, use straps, neutral grip',
                    hintStyle: theme.type.body.secondary,
                    counterText: '${text.characters.length} / 140',
                    counterStyle: theme.type.finePrint.secondary,
                    filled: true,
                    fillColor: theme.colors.bgControl,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: theme.colors.borderMain),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: theme.colors.borderAccent),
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
                    child: Text('Delete note', style: theme.type.body.error),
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
