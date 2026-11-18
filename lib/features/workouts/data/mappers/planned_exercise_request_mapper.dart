import 'package:fitai/features/workouts/data/models/workouts_requests.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/data/mappers/planned_set_request_mapper.dart';

class PlannedExerciseRequestMapper {
  const PlannedExerciseRequestMapper._();

  static PlannedExerciseRequest map(PlannedExerciseInput input) => PlannedExerciseRequest(
    exerciseId: input.exerciseId,
    notes: input.notes,
    restSeconds: input.restSeconds,
    sets: input.sets?.map(PlannedSetRequestMapper.map).toList(growable: false),
  );
}
