import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class WorkoutOverviewInitialParams {
  const WorkoutOverviewInitialParams({this.workoutId = ''})
    : workout = null,
      programId = null,
      templateId = null,
      date = null;

  const WorkoutOverviewInitialParams.fromTemplate({
    required String this.programId,
    required String this.templateId,
    required this.date,
    WorkoutTemplate? preview,
  }) : workoutId = '', workout = preview;

  factory WorkoutOverviewInitialParams.fromWorkout(Workout value, {DateTime? previewDate}) {
    if (value is WorkoutTemplate) {
      return WorkoutOverviewInitialParams.fromTemplate(programId: value.programId!, templateId: value.id,
        date: previewDate ?? value.scheduledDate, preview: value);
    }
    return WorkoutOverviewInitialParams._session(value);
  }

  WorkoutOverviewInitialParams._session(Workout value) : workoutId = value.id, workout = value,
    programId = value.programId, templateId = null, date = null;

  final String? programId, templateId;
  final DateTime? date;

  final Workout? workout;

  final String workoutId;

  static WorkoutOverviewInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutOverviewInitialParams ? extra : const WorkoutOverviewInitialParams();
}
