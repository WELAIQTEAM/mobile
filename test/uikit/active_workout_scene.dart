part of 'active_workout_golden_test.dart';

// Crops use the native coordinates of Figma frame 628:16055.
const _sceneRegions = <String, Rect?>{
  'active_screen': null,
  'active_scale': Rect.fromLTWH(16, 241, 361, 6),
  'active_warmup': Rect.fromLTWH(16, 275, 361, 224),
  'active_set_log': Rect.fromLTWH(33, 375, 327, 61),
  'active_superset': Rect.fromLTWH(16, 542, 361, 630),
};

class _WorkoutActions extends Fake implements WorkoutViewModel {}

class _ExerciseLog extends Fake implements ExerciseSetsViewModel {
  _ExerciseLog(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
}

Future<void> _pumpWorkout(
  WidgetTester tester, {
  int exerciseIndex = 3,
  int setIndex = 0,
  Size viewport = const Size(393, 2411),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = viewport;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  const items = [
    ('cat_cow', 'Cat-cow', 'warmup', null, 45, 5, null, 0),
    ('deadlift', 'Romanian deadlift', 'working', 72, null, 10, 'a', 135),
    ('goblet', 'Goblet squat', 'working', 60, null, 10, 'a', 135),
    ('squat_hold', 'Squat hold', 'working', null, null, 15, null, 135),
    ('kickback', 'Cable kickback', 'working', 72, null, 10, 'b', 105),
    ('abductor', 'Abductor machine', 'working', 60, null, 10, 'b', 135),
    ('stretch', 'Stretching', 'cooldown', null, 120, 3, null, 0),
  ];
  final exercises = <WorkoutExercise>[];
  final executions = <WorkoutExerciseExecution>[];
  for (final (id, title, kind, kg, seconds, reps, superset, rest) in items) {
    final planned = PlannedExercise(
      id: id,
      exerciseId: id,
      position: exercises.length,
      restSeconds: rest,
      supersetId: superset,
      sets: [
        for (var i = 0; i < (kind == 'working' ? 3 : 1); i++)
          PlannedSet(
            id: '$id-$i',
            position: i,
            kind: kind,
            targetDurationSec: seconds,
            targetWeightKg: kg,
            minReps: reps,
          ),
      ],
    );
    final url = 'https://workout.invalid/$id';
    exercises.add(
      WorkoutExercise(
        planned,
        Exercise(id: id, name: title, measurementType: 'reps', categoryId: 0, muscles: const [], imageUrl: url),
      ),
    );
    if (kind == 'warmup' || superset == 'a') {
      executions.add(
        WorkoutExerciseExecution(
          id: id,
          plannedExerciseId: id,
          actualExerciseId: id,
          outcome: 'performed',
          sets: [
            for (final set in planned.sets)
              WorkoutSetExecution(
                id: set.id,
                plannedSetId: set.id,
                kind: kind,
                weightKg: kg,
                repetitions: reps,
                durationSec: seconds,
                outcome: set.position == 2 ? WorkoutSetOutcome.skipped : WorkoutSetOutcome.performed,
              ),
          ],
        ),
      );
    }
    await tester.runAsync(() async {
      final provider = CachedNetworkImageProvider(url);
      if (PaintingBinding.instance.imageCache.containsKey(provider)) return;
      final bytes = await File('test/uikit/fixtures/$id.png').readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      PaintingBinding.instance.imageCache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
      );
    });
  }
  final statusBar = MemoryImage(File('test/uikit/fixtures/workout_status_bar.png').readAsBytesSync());
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.runAsync(() => precacheImage(statusBar, tester.element(find.byType(SizedBox).last)));
  final workout = Workout(
    id: 'test',
    title: 'Legs & glutes',
    status: 'in_progress',
    startedAt: DateTime.now().subtract(const Duration(minutes: 18, seconds: 24)),
    plan: [for (final e in exercises) e.planned],
    executions: executions,
  );
  final state = WorkoutPresentationViewState(
    params: WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title, exercises: exercises),
    workout: workout,
    exerciseIndex: exerciseIndex,
    setIndex: setIndex,
    phase: WorkoutPhase.set,
    isCollapsed: false,
    seconds: 0,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: fitTheme(),
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: _frame,
        child: MediaQuery(
          data: MediaQueryData.fromView(tester.view).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              WorkoutListView(
                state: state,
                viewModel: _WorkoutActions(),
                onOpenExercise: (_) {},
                setsForExercise: (id) => _ExerciseLog(ExerciseSetsPresentationViewState.initial(id, state)),
              ),
              Positioned(top: 0, left: 0, right: 0, height: 44, child: Image(image: statusBar)),
              Positioned(
                bottom: 7,
                left: 129.5,
                width: 134,
                height: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
