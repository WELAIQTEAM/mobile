import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart' show FileInfo;
import 'package:flutter_test/flutter_test.dart';
// Test implementation of the platform behind the project's video_player dependency.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _StillVideo extends VideoPlayerPlatform {
  _StillVideo(this.image);
  final ImageProvider image;
  int nextPlayer = 0;
  @override
  Future<void> init() async {}
  @override
  Future<int> createWithOptions(VideoCreationOptions options) async => ++nextPlayer;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 10),
      size: const Size(393, 852),
    ),
  );
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => Image(image: image, fit: BoxFit.cover);
}

class _Cache extends Fake implements ExerciseVideoCache {
  @override
  Future<FileInfo?> cached(String url) async => null;
  @override
  void cacheCurrent(String url) {}
}

class _Model extends Fake implements WorkoutViewModel {
  _Model(this.state);
  @override
  final WorkoutPresentationViewState state;
  @override
  Stream<WorkoutViewState> get stream => const Stream.empty();
  @override
  WorkoutRestNext? get restNext => WorkoutRestNext.from(
    state,
    const WorkoutResumeProgress(exerciseIndex: 4, setIndex: 0, weightKg: 72, repetitions: 15),
  );
  @override
  Future<void> selectExercise(int index) async {}
}

class _Sets extends Fake implements ExerciseSetsViewModel {
  _Sets(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
}

Widget videoSessionWithStill({required bool rest, required ImageProvider still}) {
  final platform = VideoPlayerPlatform.instance;
  VideoPlayerPlatform.instance = _StillVideo(still);
  final cache = _Cache();
  getIt.registerSingleton<ExerciseVideoCache>(cache);
  getIt.registerSingleton<ExerciseVideoWarmup>(ExerciseVideoWarmup(cache));
  addTearDown(() async {
    await getIt.unregister<ExerciseVideoWarmup>();
    await getIt.unregister<ExerciseVideoCache>();
    VideoPlayerPlatform.instance = platform;
  });
  final exercises = [
    for (final (index, item) in [
      ('cat_cow', 'Cat-cow', 1, null, 5, null),
      ('deadlift', 'Romanian deadlift', 3, 'a', 10, 72),
      ('goblet', 'Goblet squat', 3, 'a', 10, 60),
      ('squat_hold', 'Squat hold', 3, null, 15, null),
      ('kickback', 'Cable kickback', 3, 'b', 15, 72),
      ('abductor', 'Abductor', 3, 'b', 15, 60),
      ('stretch', 'Stretching', 1, null, 3, null),
    ].indexed)
      WorkoutExercise(
        PlannedExercise(
          id: item.$1,
          exerciseId: item.$1,
          position: index,
          supersetId: item.$4,
          sets: [
            for (var j = 0; j < item.$3; j++)
              PlannedSet(
                id: '${item.$1}-$j',
                position: j,
                kind: index == 0
                    ? 'warmup'
                    : index == 6
                    ? 'cooldown'
                    : 'working',
                minReps: item.$5,
                targetWeightKg: item.$6,
              ),
          ],
        ),
        Exercise(
          id: item.$1,
          name: item.$2,
          measurementType: 'reps',
          categoryId: 0,
          muscles: const [],
          imageUrl: 'https://workout.invalid/${item.$1}',
          videoUrl: 'https://workout.invalid/${item.$1}.mp4',
          instructionText: 'Keep your back straight.',
        ),
      ),
  ];
  final logged = rest
      ? {
          0: [0],
          2: [0],
          3: [0, 1, 2],
        }
      : {
          0: [0],
          1: [0, 2],
          2: [0, 1],
        };
  final workout = Workout(
    id: 'legs',
    title: 'Legs & glutes',
    status: 'in_progress',
    startedAt: DateTime.now().subtract(const Duration(minutes: 18, seconds: 24)),
    plan: [for (final e in exercises) e.planned],
    executions: [
      for (final entry in logged.entries)
        WorkoutExerciseExecution(
          id: 'done-${entry.key}',
          plannedExerciseId: exercises[entry.key].planned.id,
          actualExerciseId: exercises[entry.key].exercise.id,
          outcome: 'performed',
          sets: [
            for (final j in entry.value)
              WorkoutSetExecution(
                id: 'done-${entry.key}-$j',
                plannedSetId: exercises[entry.key].planned.sets[j].id,
                outcome: WorkoutSetOutcome.performed,
                kind: 'working',
              ),
          ],
        ),
    ],
  );
  final state = WorkoutPresentationViewState(
    params: WorkoutInitialParams(exercises: exercises, workoutId: workout.id),
    workout: workout,
    exerciseIndex: rest ? 3 : 1,
    setIndex: rest ? 2 : 1,
    seconds: rest ? 112 : 0,
    restDuration: 135,
    phase: rest ? WorkoutPhase.rest : WorkoutPhase.set,
    isCollapsed: false,
    showsRecordedSet: rest,
  );
  return WorkoutVideoView(
    viewModel: _Model(state),
    setsForExercise: (id) => _Sets(ExerciseSetsPresentationViewState.initial(id, state)),
  );
}
