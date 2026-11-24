part of 'active_workout_golden_test.dart';

// Figma 518:6249, excluding native system bars.
const _sceneRegions = {
  'active_screen': Rect.fromLTWH(0, 44, 393, 2333),
  'active_scale': Rect.fromLTWH(16, 245, 361, 6),
  'active_progress': Rect.fromLTWH(16, 124, 361, 97),
  'active_warmup': Rect.fromLTWH(16, 279, 361, 224),
  'active_set_log': Rect.fromLTWH(33, 379, 327, 61),
};

class _WorkoutActions extends Fake implements WorkoutViewModel {
  _WorkoutActions(this.state);
  @override
  final WorkoutViewState state;
  @override
  Stream<WorkoutViewState> get stream => const Stream.empty();
}

class _ExerciseLog extends Fake implements ExerciseSetsViewModel {
  _ExerciseLog(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
}

Future<void> _pumpWorkout(
  WidgetTester tester, {
  bool video = false,
  bool nativeChrome = false,
  bool darkStatus = false,
  int exerciseIndex = 3,
  int setIndex = 0,
  Size viewport = const Size(393, 2415),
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
  await tester.runAsync(() async {
    final context = tester.element(find.byType(SizedBox).last);
    await precacheImage(statusBar, context);
    if (nativeChrome) await precacheImage(workoutStatusSymbols, context);
  });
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
      builder: nativeChrome
          ? (_, child) => RepaintBoundary(
              key: _frame,
              child: WorkoutScreenChrome(showStatus: false, child: child!),
            )
          : null,
      home: RepaintBoundary(
        key: nativeChrome ? null : _frame,
        child: MediaQuery(
          data: MediaQueryData.fromView(tester.view).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (video)
                WorkoutVideoView(
                  viewModel: _WorkoutActions(state),
                  setsForExercise: (id) => _ExerciseLog(ExerciseSetsPresentationViewState.initial(id, state)),
                )
              else
                WorkoutListView(
                  state: state,
                  viewModel: _WorkoutActions(state),
                  onOpenExercise: (_) {},
                  setsForExercise: (id) => _ExerciseLog(ExerciseSetsPresentationViewState.initial(id, state)),
                ),
              if (nativeChrome)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 44,
                  child: IgnorePointer(
                    child: Image(image: workoutStatusSymbols, color: darkStatus ? Colors.black : Colors.white),
                  ),
                ),
              if (!nativeChrome) Positioned(top: 0, left: 0, right: 0, height: 44, child: Image(image: statusBar)),
              if (!nativeChrome)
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

// Replace only the paint on the six Figma glass surfaces. All widgets, states,
// text, icons, hit areas and clipping are still supplied by the production page.
Future<void> _flattenWorkoutSurfaces(WidgetTester tester) async {
  final manifest = jsonDecode(File('test/uikit/fixtures/workout_screen_layers.json').readAsStringSync()) as Map;
  final expected = <Rect>{
    for (final row in (manifest['nodes'] as List).cast<List>())
      if (row[8] == true)
        Rect.fromLTWH(
          (row[4] as num).toDouble(),
          (row[5] as num).toDouble(),
          (row[6] as num).toDouble(),
          (row[7] as num).toDouble(),
        ),
  };
  final surfaces = find.byType(UiKitGradientSurface);
  expect(surfaces, findsNWidgets(expected.length));
  for (final element in surfaces.evaluate()) {
    final surface = find.byElementPredicate((e) => identical(e, element));
    expect(expected.remove(tester.getRect(surface)), isTrue, reason: 'Unexpected glass surface bounds');
    final blur = find.descendant(of: surface, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    final paint = find.descendant(of: blur, matching: find.byType(CustomPaint)).first;
    tester.renderObject<RenderCustomPaint>(paint).painter = const _FlatWorkoutSurface();
  }
  await tester.pump();
}

class _FlatWorkoutSurface extends CustomPainter {
  const _FlatWorkoutSurface();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff18150f));
  }

  @override
  bool shouldRepaint(_FlatWorkoutSurface oldDelegate) => false;
}
