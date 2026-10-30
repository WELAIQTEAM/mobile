import 'package:fitai/features/workouts/data/models/workouts_requests.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';

class PlannedSetRequestMapper {
  const PlannedSetRequestMapper._();

  static PlannedSetRequest map(PlannedSetInput input) =>
      PlannedSetRequest(
        setKind: input.setKind,
        minReps: input.minReps,
        maxReps: input.maxReps,
        targetWeightKg: input.targetWeightKg,
        targetDurationSec: input.targetDurationSec,
        targetDistanceM: input.targetDistanceM,
      );
}
