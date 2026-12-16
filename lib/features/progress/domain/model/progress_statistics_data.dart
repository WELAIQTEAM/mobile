import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';

typedef StatisticsSource = ({List<WorkoutHistory> history, List<CatalogMuscle> muscles});
typedef ProgressMuscle = ({int id, String name, double fraction});

typedef PersonalRecord = ({
  String exerciseId,
  String? exerciseName,
  DateTime date,
  num value,
  String unit,
  int? repetitions,
  num? previous,
});

typedef ProgressStatisticsData = ({
  int workouts,
  int sets,
  int records,
  Set<String> recordExerciseIds,
  int streak,
  PersonalRecord? latest,
  List<ProgressMuscle> muscles,
  List<double> averages,
});
