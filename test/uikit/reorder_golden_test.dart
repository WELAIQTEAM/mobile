import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' show Either, Right;
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_page.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_uikit_goldens.dart';

class _Navigator extends Fake implements WorkoutReorderNavigator {
  Workout? result;
  @override
  void close([Workout? workout]) => result = workout;
}

class _Save extends Fake implements ReorderWorkoutExercisesUseCase {
  final result = const Workout(id: 'workout', title: 'Legs & glutes', status: 'scheduled', plan: []);
  List<String>? ids;
  @override
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> execute({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) async {
    expect(workoutId, result.id);
    ids = List.of(plannedExerciseIds);
    return Right(result);
  }
}

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) _ReorderBinding();
  late ui.Image status;
  setUpAll(() async {
    if (!enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest.cast<Map>()) {
      final loader = FontLoader(entry['family'] as String);
      for (final font in (entry['fonts'] as List).cast<Map>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    final codec = await ui.instantiateImageCodec(
      await File('test/uikit/fixtures/workout_status_bar.png').readAsBytes(),
    );
    status = (await codec.getNextFrame()).image;
    codec.dispose();
  });
  tearDownAll(() {
    if (enabled) status.dispose();
  });
  for (final name in [
    'reorder',
    'reorder_flat',
    'reorder_initial',
    'reorder_empty',
    'reorder_dragging',
    'reorder_saving',
  ]) {
    final flat = name == 'reorder_flat';
    final designed = name == 'reorder' || flat;
    final dragging = name == 'reorder_dragging';
    final saving = name == 'reorder_saving';
    testWidgets(name, (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 1103);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final exercises = <WorkoutExercise>[];
      for (final (id, name, kind, group, count, seconds, kg, reps) in [
        ('cat_cow', 'Cat-cow', 'warmup', null, 2, 60, null, null),
        ('deadlift', 'Romanian deadlift', 'working', 'a', 3, null, 72, 10),
        ('goblet', 'Goblet squat', 'working', 'a', 3, null, 72, 10),
        ('squat_hold', 'Squat hold', 'working', null, 1, null, null, 15),
        ('kickback', 'Cable kickback', 'working', 'b', 3, null, null, 12),
        ('abductor', 'Abductor machine', 'working', 'b', 3, null, 72, 10),
        ('stretch', 'Stretching', 'cooldown', null, 1, 360, null, null),
      ]) {
        final url = 'https://workout.invalid/$id';
        exercises.add(
          WorkoutExercise(
            PlannedExercise(
              id: id,
              exerciseId: id,
              position: exercises.length,
              supersetId: group,
              sets: [
                for (var i = 0; i < count; i++)
                  PlannedSet(
                    id: '$id-$i',
                    position: i,
                    kind: kind,
                    targetDurationSec: seconds,
                    targetWeightKg: kg,
                    minReps: reps,
                  ),
              ],
            ),
            Exercise(id: id, name: name, imageUrl: url, measurementType: 'reps', categoryId: 0, muscles: const []),
          ),
        );
        await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(await File('test/uikit/fixtures/$id.png').readAsBytes());
          final frame = await codec.getNextFrame();
          codec.dispose();
          PaintingBinding.instance.imageCache.putIfAbsent(
            CachedNetworkImageProvider(url),
            () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
          );
        });
      }
      final params = WorkoutReorderInitialParams(
        workoutId: 'workout',
        workoutTitle: 'Legs & glutes',
        exercises: name == 'reorder_empty' ? [] : exercises,
      );
      final state = WorkoutReorderPresentationViewState.initial(params);
      final save = _Save();
      final navigator = _Navigator();
      final vm = WorkoutReorderViewModel(
        WorkoutReorderPresentationViewState(
          groups: state.groups,
          originalIds: designed || saving ? state.orderedIds.reversed.toList() : state.orderedIds,
          saveResult: saving ? const FutureResult.pending() : state.saveResult,
        ),
        params,
        navigator,
        save,
      );
      getIt.registerFactoryParam<WorkoutReorderViewModel, WorkoutReorderInitialParams, dynamic>((_, _) => vm);
      addTearDown(() => getIt.unregister<WorkoutReorderViewModel>());
      await tester.pumpWidget(
        MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          builder: dragging ? (_, child) => RepaintBoundary(key: const Key('drag-frame'), child: child!) : null,
          home: RepaintBoundary(
            key: const Key('reorder'),
            child: MediaQuery(
              data: MediaQueryData.fromView(tester.view).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WorkoutReorderPage(initialParams: params),
                  Positioned(top: 0, left: 0, right: 0, height: 44, child: RawImage(image: status)),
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
      if (saving) {
        await tester.pump(const Duration(milliseconds: 250));
      } else {
        await tester.pumpAndSettle();
      }
      final button = tester.widget<UiKitButton>(find.byType(UiKitButton));
      expect(button.loading, saving);
      expect(button.onPressed != null, designed);
      if (name == 'reorder_empty') expect(find.textContaining('0 EXERCISES'), findsOneWidget);
      final capture = find.byKey(const Key('reorder'));
      if (flat) {
        final surfaces = find.byType(UiKitGradientSurface);
        expect(surfaces, findsNWidgets(6));
        final bounds = <Rect>[];
        for (final element in surfaces.evaluate()) {
          final surface = find.byElementPredicate((e) => e == element);
          bounds.add(tester.getRect(surface));
          final blur = find.descendant(of: surface, matching: find.byType(BackdropFilter)).first;
          tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
          final paint = find.descendant(of: blur, matching: find.byType(CustomPaint)).first;
          tester.renderObject<RenderCustomPaint>(paint).painter = const _FlatPaint();
        }
        await tester.pump();
        expect([for (final e in surfaces.evaluate()) tester.getRect(find.byElementPredicate((x) => x == e))], bounds);
      }
      if (dragging) {
        final handle = find.byType(ReorderableDragStartListener).first;
        final initialRowY = tester.getCenter(find.text('Cat-cow')).dy;
        final gesture = await tester.startGesture(tester.getCenter(handle));
        await gesture.moveBy(const Offset(0, 24));
        await tester.pump();
        await gesture.moveBy(const Offset(0, 42));
        await tester.pump(const Duration(milliseconds: 180));
        expect(find.text('Cat-cow'), findsOneWidget);
        expect(tester.getCenter(find.text('Cat-cow')).dy, greaterThan(initialRowY + 25));
        await expectUIKitGolden(find.byKey(const Key('drag-frame')), name, folder: 'pages/WorkoutReorderPage');
        await gesture.up();
        await tester.pumpAndSettle();
        return;
      }
      await expectUIKitGolden(capture, name, folder: 'pages/WorkoutReorderPage');
      if (!designed) return;
      final reorderItem = tester.widget<ReorderableListView>(find.byType(ReorderableListView)).onReorderItem!;
      final lastGroup = vm.state.groups.length - 1;
      reorderItem(0, lastGroup);
      expect(vm.state.groups.last.single.exercise.name, 'Cat-cow');
      reorderItem(lastGroup, 0);
      await tester.pumpAndSettle();
      expect(vm.state.groups.first.single.exercise.name, 'Cat-cow');
      await tester.dragFrom(
        tester.getCenter(find.text('A1')),
        tester.getCenter(find.text('A2')) - tester.getCenter(find.text('A1')),
      );
      await tester.pumpAndSettle();
      expect(vm.state.groups[1].first.exercise.name, 'Goblet squat');
      await tester.tap(find.byType(UiKitButton));
      await tester.pumpAndSettle();
      expect(save.ids, ['cat_cow', 'goblet', 'deadlift', 'squat_hold', 'kickback', 'abductor', 'stretch']);
      expect(navigator.result, same(save.result));
    }, skip: !enabled || (!designed && !autoUpdateGoldenFiles));
  }
}

class _ReorderBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _FlatPaint extends CustomPainter {
  const _FlatPaint();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff18150f));
  @override
  bool shouldRepaint(_FlatPaint oldDelegate) => false;
}
