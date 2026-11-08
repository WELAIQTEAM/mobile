import 'package:fitai/features/workouts/data/models/workouts_requests.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';

class SetExecutionRequestMapper {
  const SetExecutionRequestMapper._();

  static SetExecutionRequest map(SetExecutionInput input) => SetExecutionRequest(
    outcome: input.outcome,
    plannedSetId: input.plannedSetId,
    setKind: input.setKind,
    reps: input.reps,
    weightKg: input.weightKg,
    durationSec: input.durationSec,
    distanceM: input.distanceM,
    startedAtMs: input.startedAtMs,
    finishedAtMs: input.finishedAtMs,
  );
}
