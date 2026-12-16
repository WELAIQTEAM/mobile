import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';

class WorkoutSetDraft {
  const WorkoutSetDraft({this.weightKg, this.repetitions, this.durationSec, this.distanceM});

  final num? weightKg;
  final int? repetitions;
  final int? durationSec;
  final num? distanceM;

  WorkoutSetDraft withDefaults({num? weightKg, int? repetitions}) {
    final weight = this.weightKg ?? weightKg;
    final reps = this.repetitions ?? repetitions;
    if (weight == this.weightKg && reps == this.repetitions) return this;
    return WorkoutSetDraft(weightKg: weight, repetitions: reps, durationSec: durationSec, distanceM: distanceM);
  }

  // Elapsed time and planned duration are not measurements of a performed set.
  WorkoutSetDraft? forMeasurement(String type) {
    final values = switch (type) {
      'reps' => WorkoutSetDraft(repetitions: repetitions ?? 0, weightKg: weightKg),
      'reps_weight' => WorkoutSetDraft(repetitions: repetitions ?? 0, weightKg: weightKg ?? 0),
      'duration' when durationSec != null => WorkoutSetDraft(durationSec: durationSec, distanceM: distanceM),
      'distance_duration' when durationSec != null && distanceM != null => WorkoutSetDraft(
        durationSec: durationSec,
        distanceM: distanceM,
      ),
      _ => null,
    };
    if (values == null) return null;
    for (final value in [values.weightKg, values.repetitions, values.durationSec, values.distanceM]) {
      if (value != null && (!value.isFinite || value < 0)) return null;
    }
    return values;
  }

  WorkoutSetDraft edited({num? weightKg, int? repetitions}) => WorkoutSetDraft(
    weightKg: weightKg?.clamp(0, 9999) ?? this.weightKg,
    repetitions: repetitions?.clamp(0, 9999) ?? this.repetitions,
    durationSec: durationSec,
    distanceM: distanceM,
  );
}

class WorkoutSetDrafts {
  const WorkoutSetDrafts() : planned = const {}, extras = const {}, _nextId = 0;
  const WorkoutSetDrafts._(this.planned, this.extras, this._nextId);

  final Map<String, WorkoutSetDraft> planned;
  final Map<String, Map<int, WorkoutSetDraft>> extras;
  final int _nextId;

  WorkoutSetDraft? operator [](WorkoutSetInputTarget target) => switch (target) {
    PlannedWorkoutSetInputTarget() => planned[target.setId],
    ExtraWorkoutSetInputTarget() => extras[target.exerciseId]?[target.setId],
  };

  WorkoutSetDraft forSet(PlannedSet set) => (planned[set.id] ?? const WorkoutSetDraft()).withDefaults(
    weightKg: set.targetWeightKg,
    repetitions: set.reps,
  );

  WorkoutSetDrafts withProgress(List<WorkoutExercise> exercises, WorkoutResumeProgress progress) {
    final row = exercises.elementAtOrNull(progress.exerciseIndex);
    final set = row?.planned.sessionSets.elementAtOrNull(progress.setIndex);
    if (set == null) return this;
    final draft = planned[set.id] ?? const WorkoutSetDraft();
    return withPlanned(
      set.id,
      draft.withDefaults(weightKg: progress.weightKg, repetitions: progress.repetitions),
    );
  }

  WorkoutSetDrafts withPlanned(String id, WorkoutSetDraft draft) {
    if (identical(planned[id], draft)) return this;
    return WorkoutSetDrafts._(Map.unmodifiable({...planned, id: draft}), extras, _nextId);
  }

  WorkoutSetDrafts withExtra(String exerciseId, WorkoutSetDraft draft, {int? id}) {
    final rows = {...?extras[exerciseId], id ?? _nextId: draft};
    return WorkoutSetDrafts._(
      planned,
      Map.unmodifiable({...extras, exerciseId: Map<int, WorkoutSetDraft>.unmodifiable(rows)}),
      id == null ? _nextId + 1 : _nextId,
    );
  }

  // An older request must never clear a draft edited while the write was pending.
  WorkoutSetDrafts recorded(WorkoutSetInputTarget target, WorkoutSetDraft? submitted) {
    if (submitted == null || !identical(this[target], submitted)) return this;
    switch (target) {
      case PlannedWorkoutSetInputTarget():
        final remaining = {...planned}..remove(target.setId);
        return WorkoutSetDrafts._(Map.unmodifiable(remaining), extras, _nextId);
      case ExtraWorkoutSetInputTarget():
        final remaining = {...extras[target.exerciseId]!}..remove(target.setId);
        final updated = {...extras};
        if (remaining.isEmpty) {
          updated.remove(target.exerciseId);
        } else {
          updated[target.exerciseId] = Map.unmodifiable(remaining);
        }
        return WorkoutSetDrafts._(planned, Map.unmodifiable(updated), _nextId);
    }
  }
}
