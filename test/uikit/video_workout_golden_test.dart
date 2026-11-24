import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_view.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_stage.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_uikit_goldens.dart';
import 'workout_screen_chrome.dart';
import 'workout_video_golden_session.dart';
import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';

class _VideoBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) _VideoBinding();
  setUpAll(() async {
    if (!enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest) {
      final family = entry['family'] as String;
      if (!{FontFamily.onest, FontFamily.firaSansExtraCondensed, 'MaterialIcons'}.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in entry['fonts']) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  testWidgets('Video dock logs the displayed set and Technique shows its instructions', (tester) async {
    final session = WorkoutPresentationViewState.initial(
      WorkoutInitialParams(
        exercises: const [
          WorkoutExercise(
            PlannedExercise(
              id: 'planned',
              exerciseId: 'ex',
              position: 1,
              sets: [
                PlannedSet(id: 'first', position: 1, kind: 'working', minReps: 8),
                PlannedSet(id: 'second', position: 2, kind: 'working', minReps: 10, targetWeightKg: 12.5),
              ],
            ),
            Exercise(
              id: 'ex',
              name: 'Raise',
              measurementType: 'reps',
              categoryId: 1,
              muscles: [],
              instructionText: 'Keep your elbows still.',
            ),
          ),
        ],
      ),
    ).copyWith(setIndex: 1);
    final sets = _Sets(ExerciseSetsPresentationViewState(workout: session, exerciseId: 'planned'));
    await tester.pumpWidget(
      MaterialApp(
        theme: fitTheme(),
        home: WorkoutVideoView(viewModel: _Session(session), setsForExercise: (_) => sets),
      ),
    );
    expect(find.text('Set 2 · 13 kg × 10'), findsOneWidget);
    await tester.tap(find.text('LOG SET'));
    expect(sets.logged, 1);
    await tester.tap(find.text('Technique'));
    await tester.pump();
    expect(find.text('Keep your elbows still.'), findsOneWidget);
    await tester.tap(find.text('Overview'));
    await tester.pump();
    expect(find.text('Keep your elbows still.'), findsNothing);
  });
  for (final entry in const {
    'rest_screen_full_flat': null,
    'video_workout_full_flat': null,
    'video_finish_flat': null,
    'video_duplicate_flat': null,
    'rest_screen_full': null,
    'video_workout_full': null,
    'video_finish': null,
    'video_duplicate': null,
    'rest_screen': Rect.fromLTRB(0, 44, 393, 818),
    'rest_timer': Rect.fromLTRB(78, 240, 315, 536),
    'rest_next': Rect.fromLTRB(16, 664, 377, 738),
    'video_workout': Rect.fromLTRB(0, 44, 393, 818),
    'video_header': Rect.fromLTRB(0, 48, 393, 120),
    'video_title': Rect.fromLTRB(12, 132, 381, 242),
    'video_mode': Rect.fromLTRB(100, 688, 292, 733),
    'video_dock': Rect.fromLTRB(8, 734, 385, 811),
  }.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final rest = entry.key.startsWith('rest_');
      final image = FileImage(File('test/uikit/fixtures/${rest ? 'rest_workout' : 'video_workout'}.png'));
      if (rest) {
        await tester.runAsync(() async {
          for (final name in ['kickback', 'abductor']) {
            final provider = CachedNetworkImageProvider('https://workout.invalid/$name');
            if (PaintingBinding.instance.imageCache.containsKey(provider)) continue;
            final codec = await ui.instantiateImageCodec(File('test/uikit/fixtures/$name.png').readAsBytesSync());
            final frame = await codec.getNextFrame();
            codec.dispose();
            PaintingBinding.instance.imageCache.putIfAbsent(
              provider,
              () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
            );
          }
        });
      }
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final full = entry.value == null;
      await tester.runAsync(() async {
        final context = tester.element(find.byType(SizedBox).last);
        await precacheImage(image, context);
        if (full) await precacheImage(workoutStatusSymbols, context);
      });
      final session = full ? videoSessionWithStill(rest: rest, still: image) : null;
      const frame = Key('frame');
      await tester.pumpWidget(
        MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          builder: full
              ? (_, child) => RepaintBoundary(
                  key: frame,
                  child: WorkoutScreenChrome(showStatus: false, child: child!),
                )
              : null,
          home: MediaQuery(
            data: const MediaQueryData(size: Size(393, 852), padding: EdgeInsets.only(top: 44, bottom: 34)),
            child: RepaintBoundary(
              key: full ? null : frame,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  session ??
                      WorkoutVideoStage(
                        rest: rest
                            ? WorkoutRestView(
                                seconds: 112,
                                duration: 135,
                                next: const WorkoutRestNext(
                                  'Up next · Superset 2',
                                  'Cable kickback + Abductor',
                                  '3 rounds · 72 kg × 15 · 60 kg × 15',
                                  ['https://workout.invalid/kickback', 'https://workout.invalid/abductor'],
                                ),
                                onAdjust: (_) {},
                                onSkip: () {},
                              )
                            : null,
                        video: Image(image: image, fit: BoxFit.cover),
                        header: WorkoutVideoHeader(
                          spacing: rest ? 12 : 8,
                          elapsed: '18:24',
                          done: 5,
                          total: 17,
                          onBack: () {},
                          onFinish: () {},
                          onMore: () {},
                          segments: [
                            WorkoutSegmentState.highlighted,
                            WorkoutSegmentState.highlighted,
                            WorkoutSegmentState.partial,
                            ...[
                              rest ? WorkoutSegmentState.highlighted : WorkoutSegmentState.waiting,
                              WorkoutSegmentState.waiting,
                              WorkoutSegmentState.waiting,
                              WorkoutSegmentState.waiting,
                            ],
                          ],
                        ),
                        title: const WorkoutVideoTitle(
                          caption: 'Superset 1 · Round 2 of 3',
                          title: 'Romanian deadlift',
                          chips: [
                            (badge: 'A1', label: 'RDL 72 kg × 10', current: true),
                            (badge: 'A2', label: 'Goblet 60 kg × 10', current: false),
                          ],
                        ),
                        mode: const WorkoutVideoModeSelector(),
                        dock: WorkoutVideoDock(summary: 'Round 2 · 72 kg × 10', logLabel: 'Log A1', onLog: () {}),
                      ),
                  if (full)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 44,
                      child: IgnorePointer(child: Image(image: workoutStatusSymbols)),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (full) {
        expect(find.byType(WorkoutVideoView), findsOneWidget);
        expect(find.text('· 5 / 17 sets'), findsOneWidget);
        if (!rest) expect(find.text('Round 2 · 72 kg × 10'), findsOneWidget);
      }
      if (entry.key.startsWith('video_finish')) {
        showWorkoutFinishSheet(tester.element(find.byType(WorkoutVideoStage)), 2);
        await tester.pumpAndSettle();
        expect(find.text('2 SETS NOT LOGGED'), findsOneWidget);
      }
      if (entry.key.endsWith('_flat')) await flattenWorkoutCapture(tester);
      await expectUIKitGolden(
        find.byKey(frame),
        entry.key,
        region: entry.value,
        folder: full ? 'pages/${rest ? 'WorkoutRestView' : 'WorkoutVideoView'}' : null,
      );
    }, skip: !enabled);
  }
}

class _Session extends Fake implements WorkoutViewModel {
  _Session(this.state);
  @override
  final WorkoutViewState state;
  @override
  Stream<WorkoutViewState> get stream => const Stream.empty();
  @override
  void showWorkoutList() {}
}

class _Sets extends Fake implements ExerciseSetsViewModel {
  _Sets(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
  int? logged;
  @override
  Future<void> logSet(int index) async {
    logged = index;
  }
}
