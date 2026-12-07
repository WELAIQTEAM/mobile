import 'package:fitai/features/home/domain/model/training_program.dart';

class WorkoutJournalInitialParams {
  const WorkoutJournalInitialParams({this.date, this.program});
  final DateTime? date;
  final TrainingProgram? program;

  static WorkoutJournalInitialParams fromRouteExtra(Object? extra) =>
      extra is WorkoutJournalInitialParams ? extra : const WorkoutJournalInitialParams();
}
