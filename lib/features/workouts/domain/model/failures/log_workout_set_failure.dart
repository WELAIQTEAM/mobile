import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

class LogWorkoutSetFailure {
  const LogWorkoutSetFailure(this.cause);

  final WorkoutFailure cause;
}
