import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/workout_design.dart';

typedef EditJournalSet = void Function(WorkoutSetExecution set, JournalValues value);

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
    Widget row(int index) {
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
      final row = build(
        firstChanged: timed ? v.seconds != set.durationSec : v.weight != set.weightKg,
        secondChanged: distance ? v.distance != set.distanceM : v.reps != set.repetitions,
        number: index + 1,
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
      return _JournalSwipeRow(key: ValueKey(set.id), enabled: !state.saving, child: row);
    }

    return UiKitSetLog(
      blurActions: false,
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

class _JournalSwipeRow extends StatefulWidget {
  const _JournalSwipeRow({super.key, required this.child, required this.enabled});
  final Widget child;
  final bool enabled;
  @override
  State<_JournalSwipeRow> createState() => _JournalSwipeRowState();
}

class _JournalSwipeRowState extends State<_JournalSwipeRow> {
  double offset = 0;
  bool dragging = false;
  static const extent = 88.0;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onHorizontalDragStart: widget.enabled ? (_) => setState(() => dragging = true) : null,
    onHorizontalDragUpdate: widget.enabled
        ? (d) => setState(() => offset = (offset - d.delta.dx).clamp(0, extent))
        : null,
    onHorizontalDragCancel: () => setState(() {
      dragging = false;
      offset = 0;
    }),
    onHorizontalDragEnd: widget.enabled
        ? (d) => setState(() {
            dragging = false;
            final velocity = d.primaryVelocity ?? 0;
            offset = velocity.abs() > 250 ? (velocity < 0 ? extent : 0) : (offset > extent / 2 ? extent : 0);
          })
        : null,
    child: ClipRect(
      clipBehavior: offset == 0 ? Clip.none : Clip.hardEdge,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          if (offset > 0)
            Positioned(
              right: 0,
              child: Semantics(
                button: true,
                enabled: false,
                child: Container(
                  width: 80,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: WorkoutColors.destructive.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Delete', style: WorkoutText.restCardTitle),
                ),
              ),
            ),
          TweenAnimationBuilder<double>(
            duration: dragging ? Duration.zero : const Duration(milliseconds: 180),
            tween: Tween(end: offset),
            builder: (_, value, child) => Transform.translate(offset: Offset(-value, 0), child: child),
            child: ColoredBox(color: WorkoutColors.panel, child: widget.child),
          ),
        ],
      ),
    ),
  );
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
