import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'fitai',
    dartOut: 'lib/core/watch_sync/watch_sync.g.dart',
    kotlinOut: 'android/app/src/main/kotlin/com/fitai/fitai/watchsync/WatchSync.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.fitai.fitai.watchsync'),
  ),
)
class WatchWorkout {
  WatchWorkout({
    required this.id,
    required this.title,
    required this.status,
    required this.scheduledDate,
    required this.startedAt,
    required this.finishedAt,
    required this.notes,
    required this.plan,
    required this.executions,
  });
  String id;
  String title;
  String status;
  String? scheduledDate;
  String? startedAt;
  String? finishedAt;
  String? notes;
  List<WatchPlannedExercise> plan;
  List<WatchWorkoutExerciseExecution> executions;
}

class WatchPlannedExercise {
  WatchPlannedExercise({
    required this.id,
    required this.exerciseId,
    required this.position,
    required this.notes,
    required this.sets,
  });
  String id;
  String exerciseId;
  int position;
  String? notes;
  List<WatchPlannedSet> sets;
}

class WatchPlannedSet {
  WatchPlannedSet({
    required this.id,
    required this.position,
    required this.kind,
    required this.minReps,
    required this.maxReps,
    required this.targetWeightKg,
    required this.targetDurationSec,
    required this.targetDistanceM,
  });
  String id;
  int position;
  String kind;
  int? minReps;
  int? maxReps;
  double? targetWeightKg;
  int? targetDurationSec;
  double? targetDistanceM;
}

enum WatchWorkoutSetOutcome { performed, skipped }

class WatchWorkoutExerciseExecution {
  WatchWorkoutExerciseExecution({
    required this.id,
    required this.plannedExerciseId,
    required this.actualExerciseId,
    required this.outcome,
    required this.position,
    required this.notes,
    required this.sets,
  });
  String id;
  String? plannedExerciseId;
  String? actualExerciseId;
  String outcome;
  int? position;
  String? notes;
  List<WatchWorkoutSetExecution> sets;
}

class WatchWorkoutSetExecution {
  WatchWorkoutSetExecution({
    required this.id,
    required this.plannedSetId,
    required this.outcome,
    required this.kind,
    required this.position,
    required this.repetitions,
    required this.weightKg,
    required this.durationSec,
    required this.distanceM,
    required this.startedAtMs,
    required this.finishedAtMs,
  });
  String id;
  String? plannedSetId;
  WatchWorkoutSetOutcome outcome;
  String? kind;
  int? position;
  int? repetitions;
  double? weightKg;
  int? durationSec;
  double? distanceM;
  int? startedAtMs;
  int? finishedAtMs;
}

@HostApi()
abstract class WatchSyncHostApi {
  @async
  void startWorkout(WatchWorkout workout);
}
