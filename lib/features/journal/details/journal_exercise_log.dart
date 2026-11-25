import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/material.dart';

typedef EditJournalSet = void Function(WorkoutSetExecution set, JournalValues value);

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class JournalExerciseLog extends StatelessWidget {
  const JournalExerciseLog({super.key, required this.state, required this.item, required this.onChange});
  final WorkoutJournalDetailsViewState state;
  final WorkoutExercise item;
  final EditJournalSet onChange;
  @override
  Widget build(BuildContext context) {
    final sets = state.setsFor(item);
    final type = item.exercise.measurementType;
    final timed = type == 'duration' || type == 'distance_duration';
    final distance = type == 'distance_duration';
    final seconds = item.planned.restSeconds;
    final planned = {for (final s in item.planned.sets) s.id: s};
    UiKitSetRow row(int index) {
      final set = sets[index], target = planned[set.plannedSetId];
      final v = state.values(set);
      final skipped = v.outcome == WorkoutSetOutcome.skipped;
      final first = timed ? v.seconds ?? target?.targetDurationSec : v.weight ?? target?.targetWeightKg;
      final second = distance ? v.distance ?? target?.targetDistanceM : v.reps ?? target?.minReps ?? target?.maxReps;
      final secondEnabled = !timed || distance || v.reps != null;
      JournalValues edited({num? a, num? b, required WorkoutSetOutcome outcome}) => (
        outcome: outcome,
        weight: timed ? v.weight : a ?? first ?? (type == 'reps_weight' ? 0 : null),
        seconds: timed ? (a ?? first ?? 0).toInt() : v.seconds,
        distance: distance ? b ?? second ?? 0 : v.distance,
        reps: distance
            ? v.reps
            : secondEnabled
            ? (b ?? second ?? 0).toInt()
            : null,
      );
      final lastPerformed =
          !skipped &&
          (set.plannedSetId == null ||
              sets.where((s) => state.values(s).outcome == WorkoutSetOutcome.performed).length == 1 &&
                  state.executionFor(item).outcome != 'skipped');
      final build = skipped ? UiKitSetRow.skipped : UiKitSetRow.completed;
      return build(
        key: ValueKey(set.id),
        number: index + 1,
        listStyle: true,
        journalEntry: true,
        target: _target(target),
        firstValue: first == null ? null : journalNumber(first),
        secondValue: second == null ? null : journalNumber(second),
        onEditFirst: state.saving
            ? null
            : (
                label: timed ? 'Seconds' : 'Weight (kg)',
                decimal: !timed,
                onChanged: (n) => onChange(set, edited(a: n, outcome: WorkoutSetOutcome.performed)),
              ),
        onEditSecond: state.saving || !secondEnabled
            ? null
            : (
                label: distance ? 'Distance (m)' : 'Reps',
                decimal: distance,
                onChanged: (n) => onChange(set, edited(b: n, outcome: WorkoutSetOutcome.performed)),
              ),
        onComplete: state.saving || lastPerformed
            ? null
            : () => onChange(set, edited(outcome: skipped ? WorkoutSetOutcome.performed : WorkoutSetOutcome.skipped)),
      );
    }

    return UiKitSetLog(
      listStyle: true,
      firstColumnLabel: timed ? 'SEC' : 'KG',
      secondColumnLabel: distance ? 'M' : 'REPS',
      rows: [for (var i = 0; i < sets.length; i++) row(i)],
      showRest: state.mode == JournalDetailsMode.review,
      restEnabled: false,
      restLabel: seconds == 0 ? 'Rest off' : 'Rest ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
      onAddSet: null,
    );
  }
}

String _target(PlannedSet? p) {
  if (p == null) return '—';
  return [
    if (p.targetWeightKg != null) '${journalNumber(p.targetWeightKg!)} kg',
    if (p.targetDurationSec != null)
      p.targetDurationSec! >= 60 && p.targetDurationSec! % 60 == 0
          ? '${p.targetDurationSec! ~/ 60} min'
          : '${p.targetDurationSec} sec',
    if (p.targetDistanceM != null) '${journalNumber(p.targetDistanceM!)} m',
    if (p.minReps != null || p.maxReps != null)
      p.maxReps != null && p.minReps != null && p.minReps != p.maxReps
          ? '${p.minReps}–${p.maxReps}'
          : '${p.minReps ?? p.maxReps}${p.targetWeightKg == null && p.targetDurationSec == null ? ' reps' : ''}',
  ].join(' × ');
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<String?> editJournalNote(BuildContext context, {required String initial}) {
  var text = initial;
  return showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Exercise note'),
      content: TextFormField(initialValue: initial, autofocus: true, maxLines: 3, onChanged: (v) => text = v),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(dialog, text), child: const Text('Apply')),
      ],
    ),
  );
}
