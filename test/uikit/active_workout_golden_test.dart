import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/uikit.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';

part 'active_workout_scene.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frame = Key('active-workout-golden');

void main() {
  if (_enabled) _ActiveWorkoutGoldenBinding();

  for (final listStyle in [false, true]) {
    testWidgets('Set saving stays centered in the ${listStyle ? 'list' : 'compact'} action', (tester) async {
      var recorded = 0;
      Future<void> pumpRow({required bool isLogging}) => tester.pumpWidget(
        MaterialApp(
          theme: fitTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 327,
              child: UiKitSetRow(
                number: 1,
                target: '15 reps',
                repetitions: 15,
                weight: 0,
                isActive: true,
                isCurrent: true,
                listStyle: listStyle,
                isLogging: isLogging,
                onRepetitionsChanged: (_) {},
                onWeightChanged: (_) {},
                onComplete: () => recorded++,
              ),
            ),
          ),
        ),
      );

      await pumpRow(isLogging: false);
      final action = find.byType(InkWell).last;
      final bounds = tester.getRect(action);
      await tester.tap(action);
      expect(recorded, 1);

      await pumpRow(isLogging: true);
      expect(tester.getRect(action), bounds);
      final spinner = find.descendant(of: action, matching: find.byType(CupertinoActivityIndicator));
      expect(tester.getCenter(spinner), bounds.center);
      await tester.tap(action);
      expect(recorded, 1);

      await pumpRow(isLogging: false);
      expect(spinner, findsNothing);
      await tester.tap(action);
      expect(recorded, 2);
    });
  }

  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      if (!const {'Sora', 'BarlowCondensed', 'Manrope', 'MaterialIcons'}.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false, warmUpMode: GlassWarmUpMode.never);
  });

  for (final entry in _sceneRegions.entries) {
    testWidgets('${entry.key} at 393 × 2411', (tester) async {
      await _pumpWorkout(tester);
      await expectUIKitGolden(find.byKey(_frame), entry.key, region: entry.value);
    }, skip: !_enabled);
  }
  testWidgets('Workout geometry and current set move with the session', (tester) async {
    await _pumpWorkout(tester);
    expect(tester.getRect(find.byType(UiKitWorkoutProgress)), const Rect.fromLTWH(16, 120, 361, 97));
    expect(tester.getRect(find.byType(UiKitWorkoutScale)), const Rect.fromLTWH(16, 241, 361, 6));
    expect(tester.getRect(find.byType(UiKitActiveSuperset).first), const Rect.fromLTWH(16, 542, 361, 630));
    Finder current() => find.byWidgetPredicate((w) => w is UiKitSetRow && w.isCurrent);
    expect(current(), findsOneWidget);
    expect(tester.getRect(current()), const Rect.fromLTWH(33, 1274, 327, 44));
    await _pumpWorkout(tester, exerciseIndex: 5, setIndex: 1);
    expect(current(), findsOneWidget);
    expect(tester.widget<UiKitSetRow>(current()).number, 2);
    expect(
      find.ancestor(
        of: current(),
        matching: find.byWidgetPredicate(
          (w) => w is UiKitActiveExerciseCard && w.badge == 'B2',
        ),
      ),
      findsOneWidget,
    );
  }, skip: !_enabled);
  testWidgets('Workout list scrolls to cool down on a compact phone', (tester) async {
    await _pumpWorkout(tester, viewport: const Size(320, 720));
    await tester.scrollUntilVisible(
      find.text('Stretching'),
      400,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('2 min × 3'), findsOneWidget);
    expect(find.text('FINISH'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: !_enabled);
  _golden(
    'active_button',
    '483:2220',
    const Size(361, 52),
    UiKitButton.glass(
      label: 'Add exercise',
      leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
      onPressed: () {},
    ),
  );
  _golden(
    'active_progress',
    '628:16065',
    const Size(361, 97),
    const UiKitWorkoutProgress(
      title: 'Legs & glutes',
      elapsed: '18:24',
      completedSets: 5,
      totalSets: 17,
    ),
    background: const Color(0xFF0B0A07),
  );
  final thumbnail = MemoryImage(File('test/uikit/fixtures/cat_cow.png').readAsBytesSync());
  _golden(
    'active_exercise',
    '628:16091',
    const Size(361, 201),
    UiKitActiveExerciseCard(
      title: 'Cat-cow',
      image: thumbnail,
      onTap: () {},
      onActions: () {},
      log: UiKitSetLog(
        listStyle: true,
        showRest: true,
        restEnabled: false,
        restLabel: 'Rest off',
        firstColumnLabel: 'SEC',
        rows: const [
          UiKitSetRow.completed(listStyle: true, number: 1, target: '45 sec × 5', firstValue: '45', secondValue: '5'),
        ],
        onRest: () {},
        onAddSet: () {},
      ),
    ),
    image: thumbnail,
  );

  _golden(
    'active_set_completed',
    '628:16157',
    const Size(327, 44),
    const UiKitSetRow.completed(
      listStyle: true,
      number: 1,
      target: '72 kg × 10',
      firstValue: '72',
      secondValue: '10',
    ),
    background: const Color(0xFF181510),
  );
  _golden(
    'active_set_skipped',
    '628:16159',
    const Size(327, 44),
    const UiKitSetRow.skipped(
      listStyle: true,
      number: 3,
      target: '72 kg × 10',
      firstValue: '72',
      secondValue: '10',
    ),
    background: const Color(0xFF181510),
  );
  _golden(
    'active_set_current',
    '628:16229',
    const Size(327, 44),
    _pending(1, current: true),
    background: const Color(0xFF181510),
  );
  _golden(
    'active_set_waiting',
    '628:16230',
    const Size(327, 44),
    _pending(2, current: false),
    background: const Color(0xFF181510),
  );
}

Widget _pending(int number, {required bool current}) => UiKitSetRow(
  listStyle: true,
  number: number,
  target: '15 reps',
  weight: 0,
  repetitions: 15,
  isActive: current,
  isCurrent: current,
  onRepetitionsChanged: (_) {},
  onWeightChanged: (_) {},
  onComplete: () {},
);

void _golden(String name, String id, Size size, Widget scene, {Color? background, ImageProvider? image}) {
  testWidgets('$name ($id)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (image != null) {
      const preload = Key('preload');
      await tester.pumpWidget(const MaterialApp(home: SizedBox(key: preload)));
      final context = tester.element(find.byKey(preload));
      await tester.runAsync(() => precacheImage(image, context));
    }
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _frame,
            child: Scaffold(
              backgroundColor: background,
              body: Align(alignment: Alignment.topLeft, child: scene),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectUIKitGolden(find.byKey(_frame), name);
  }, skip: !_enabled);
}

class _ActiveWorkoutGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
