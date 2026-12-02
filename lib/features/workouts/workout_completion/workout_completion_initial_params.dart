import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutCompletionInitialParams {
  const WorkoutCompletionInitialParams({this.workout, this.endedAt});
  final Workout? workout;
  final DateTime? endedAt;
  static WorkoutCompletionInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutCompletionInitialParams ? extra : const WorkoutCompletionInitialParams();
}

enum WorkoutCompletionDestination { review, saved }

typedef WorkoutCompletionResult = ({WorkoutCompletionDestination destination, Workout workout});
