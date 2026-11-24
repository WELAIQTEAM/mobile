import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' show right;
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/features/workouts/workout_overview/workout_exercise_picker.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_page.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_uikit_goldens.dart';
import 'workout_screen_chrome.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frame = Key('route-frame');
const _params = WorkoutOverviewInitialParams(workoutId: 'legs');

class _Binding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _Overview extends AppCubit<WorkoutOverviewViewState> implements WorkoutOverviewViewModel {
  _Overview(super.initialState);

  @override
  void showExercise(WorkoutExercise item) =>
      emit((state as WorkoutOverviewPresentationViewState).copyWith(selectedExercise: item));

  @override
  void closeExercise() => emit((state as WorkoutOverviewPresentationViewState).copyWith(clearSelection: true));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _exercises = [
  for (final (index, entry) in [
    ('cat_cow', 'Cat-cow', 'warmup', null, 2, 60, null, null),
    ('deadlift', 'Romanian deadlift', 'working', 'a', 3, null, 10, 72),
    ('goblet', 'Goblet squat', 'working', 'a', 3, null, 10, 72),
    ('squat_hold', 'Squat hold', 'working', null, 1, null, 15, null),
    ('kickback', 'Cable kickback', 'working', 'b', 3, null, 12, null),
    ('abductor', 'Abductor machine', 'working', 'b', 3, null, 10, 72),
    ('stretch', 'Stretching', 'cooldown', null, 1, 360, null, null),
  ].indexed)
    WorkoutExercise(
      PlannedExercise(
        id: entry.$1,
        exerciseId: entry.$1,
        position: index,
        supersetId: entry.$4,
        sets: [
          for (var i = 0; i < entry.$5; i++)
            PlannedSet(
              id: '${entry.$1}-$i',
              position: i,
              kind: entry.$3,
              targetDurationSec: entry.$6,
              minReps: entry.$7,
              targetWeightKg: entry.$8,
            ),
        ],
      ),
      Exercise(
        id: entry.$1,
        name: entry.$2,
        measurementType: entry.$6 == null ? 'reps' : 'duration',
        categoryId: 0,
        muscles: const [],
        imageUrl: 'https://workout.invalid/${entry.$1}',
        instructionText: 'Keep your back straight.',
      ),
    ),
];

Future<void> _mount(WidgetTester tester, Widget page, {double height = 852}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(393, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  final context = tester.element(find.byType(SizedBox).last);
  await tester.runAsync(() async {
    await precacheImage(workoutStatusSymbols, context);
    await precacheImage(Assets.workout.overviewFigma.provider(), context);
    for (final item in _exercises) {
      final provider = CachedNetworkImageProvider(item.exercise.imageUrl!);
      if (PaintingBinding.instance.imageCache.containsKey(provider)) continue;
      final bytes = File('test/uikit/fixtures/${item.exercise.id}.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      PaintingBinding.instance.imageCache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
      );
    }
  });
  await tester.pumpWidget(
    MaterialApp(
      theme: fitTheme(),
      debugShowCheckedModeBanner: false,
      builder: (_, child) => RepaintBoundary(
        key: _frame,
        child: WorkoutScreenChrome(
          showStatus: false,
          child: MediaQuery(
            data: MediaQueryData(
              size: Size(393, height),
              padding: const EdgeInsets.only(top: 44, bottom: 34),
              viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
            ),
            child: child!,
          ),
        ),
      ),
      home: WorkoutScreenChrome(showHomeIndicator: false, child: page),
    ),
  );
  await tester.pump(const Duration(milliseconds: 250));
}

void main() {
  if (_enabled) _Binding();
  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(entry['family'] as String);
      for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });

  // All route-only states are captured with --update-goldens. Only the
  // scheduled workout and exercise actions have current Figma frames.
  for (final scenario in [
    'scheduled',
    'scheduled_flat',
    'actions',
    'actions_flat',
    'loading',
    'error',
    'empty',
    'starting',
    'continue',
    'details',
    'picker_loading',
    'picker_error',
    'picker_empty',
    'picker_results',
    'picker_pagination',
  ]) {
    final scheduled = scenario.startsWith('scheduled');
    final actions = scenario.startsWith('actions');
    final comparable = scheduled || actions;
    testWidgets('overview route $scenario', (tester) async {
      final exercises = scenario == 'empty' ? <WorkoutExercise>[] : _exercises;
      final content = WorkoutOverviewContent(
        exercises: exercises,
        workout: Workout(
          id: 'legs',
          title: 'Legs & glutes',
          status: scenario == 'continue' ? 'in_progress' : 'scheduled',
          scheduledDate: DateTime(2025, 7, 1),
          notes: 'Build lower-body strength and improve muscle tone with this 8-exercise routine.',
          plan: [for (final item in exercises) item.planned],
        ),
      );
      final initial = WorkoutOverviewPresentationViewState.initial(_params);
      final state = initial.copyWith(
        loadResult: switch (scenario) {
          'loading' => const FutureResult.pending(),
          'error' => const FutureResult.rejected(null),
          _ => FutureResult.success(right(content)),
        },
        startResult: scenario == 'starting' ? const FutureResult.pending() : const FutureResult.empty(),
      );
      final vm = _Overview(state);
      getIt.registerFactoryParam<WorkoutOverviewViewModel, WorkoutOverviewInitialParams, dynamic>((_, _) => vm);
      addTearDown(() => getIt.unregister<WorkoutOverviewViewModel>());
      await _mount(tester, const WorkoutOverviewPage(initialParams: _params), height: scheduled ? 1467 : 852);
      if (scheduled) {
        expect(find.text('With equipment'), findsOneWidget);
        expect(find.text('72 kg × 10 reps'), findsWidgets);
        expect(find.text('72 kg × 10 reps × 3 sets'), findsNothing);
      }
      if (actions) {
        showWorkoutExerciseActions(
          context: tester.element(find.byType(WorkoutOverviewPage)),
          exercise: _exercises.firstWhere((item) => item.exercise.id == 'kickback'),
          supersetNumber: 2,
        );
        await tester.pumpAndSettle();
        expect(find.text('Reorder exercises'), findsOneWidget);
      } else if (scenario == 'details') {
        await tester.tap(find.text('Cat-cow').first);
        await tester.pumpAndSettle();
        expect(find.text('Рекомендация'), findsOneWidget);
      } else if (scenario.startsWith('picker_')) {
        showUiKitModalBottomSheet<String>(
          context: tester.element(find.byType(WorkoutOverviewPage)),
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => WorkoutExercisePicker(
            load: (_, _, _) async {
              if (scenario == 'picker_loading') return Completer<List<CatalogExerciseSummary>?>().future;
              if (scenario == 'picker_error') return null;
              final count = switch (scenario) {
                'picker_pagination' => 50,
                'picker_empty' => 0,
                _ => exercises.length,
              };
              return [
                for (var i = 0; i < count; i++)
                  CatalogExerciseSummary(
                    id: 'ex-$i',
                    name: exercises[i % exercises.length].exercise.name,
                    categoryId: 0,
                    measurementType: 'reps',
                  ),
              ];
            },
            onSelected: (_) {},
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(WorkoutExercisePicker), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      if (scenario.endsWith('_flat')) await flattenWorkoutCapture(tester);
      await expectUIKitGolden(find.byKey(_frame), 'overview_route_$scenario', folder: 'pages/WorkoutOverviewPage');
    }, skip: !_enabled || (!autoUpdateGoldenFiles && !comparable));
  }

  for (final scenario in [
    'technique',
    'no_media',
    'rest_next_set',
    'rest_next_exercise',
    'rest_finish',
    'rest_retry',
  ]) {
    testWidgets('video route $scenario', (tester) async {
      final resting = scenario.startsWith('rest_');
      final state = WorkoutPresentationViewState(
        params: WorkoutInitialParams(workoutId: 'legs', exercises: _exercises),
        exerciseIndex: 1,
        setIndex: 0,
        seconds: resting ? 112 : 0,
        restDuration: 135,
        phase: resting ? WorkoutPhase.rest : WorkoutPhase.set,
        canRetryFinish: scenario == 'rest_retry',
        isCollapsed: false,
      );
      final model = _Video(state, switch (scenario) {
        'rest_next_set' => const WorkoutRestNext('Up next · Set 2 of 3', 'Romanian deadlift', '72 kg × 10', []),
        'rest_next_exercise' => const WorkoutRestNext(
          'Up next · Exercise',
          'Goblet squat',
          'Set 1 of 3 · 72 kg × 10',
          [],
        ),
        _ => null,
      });
      await _mount(
        tester,
        WorkoutVideoView(
          viewModel: model,
          setsForExercise: (id) => _Sets(ExerciseSetsPresentationViewState.initial(id, state)),
        ),
      );
      if (scenario == 'technique') {
        await tester.tap(find.text('Technique'));
        await tester.pump();
        expect(find.text('Keep your back straight.'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await expectUIKitGolden(
        find.byKey(_frame),
        'video_route_$scenario',
        folder: 'pages/${resting ? 'WorkoutRestView' : 'WorkoutVideoView'}',
      );
    }, skip: !_enabled || !autoUpdateGoldenFiles);
  }
}

class _Video extends Fake implements WorkoutViewModel {
  _Video(this.state, this.restNext);
  @override
  final WorkoutPresentationViewState state;
  @override
  final WorkoutRestNext? restNext;
  @override
  Stream<WorkoutViewState> get stream => const Stream.empty();
}

class _Sets extends Fake implements ExerciseSetsViewModel {
  _Sets(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
}
