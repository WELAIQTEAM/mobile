import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/gen/fonts.gen.dart';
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
import 'package:flutter/rendering.dart' show RenderBackdropFilter, RenderCustomPaint;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';
import 'workout_screen_chrome.dart';
import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';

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
      const families = {FontFamily.onest, FontFamily.sora, FontFamily.firaSansExtraCondensed, 'MaterialIcons'};
      if (!families.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false, warmUpMode: GlassWarmUpMode.never);
  });

  for (final scrolled in [false, true]) {
    for (final mode in ['crop', 'full', 'flat']) {
      final full = mode != 'crop';
      final base = scrolled ? 'workout_journal_scrolled' : 'workout_journal';
      final name = mode == 'flat'
          ? '${base}_full_flat'
          : full
          ? '${base}_full'
          : base;
      testWidgets(name, (tester) async {
        await _pumpWorkout(tester, video: true, exerciseIndex: 1, viewport: const Size(393, 852), nativeChrome: full);
        await tester.tap(find.text('Tap to open log'));
        await tester.pumpAndSettle();
        final scroll = tester
            .state<ScrollableState>(
              find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)).first,
            )
            .position;
        if (scrolled) {
          scroll.jumpTo(900);
          await tester.pumpAndSettle();
          final card = find.byWidgetPredicate((w) => w is UiKitActiveExerciseCard && w.title == 'Squat hold');
          scroll.jumpTo(scroll.pixels + tester.getTopLeft(card).dy - 135);
          await tester.pumpAndSettle();
        }
        expect(find.byTooltip('Collapse to video'), findsOneWidget);
        if (mode == 'flat') await flattenWorkoutCapture(tester);
        await expectUIKitGolden(
          find.byKey(_frame),
          name,
          region: full ? null : const Rect.fromLTWH(0, 44, 393, 774),
          folder: 'pages/WorkoutVideoView',
        );
      }, skip: !_enabled);
    }
  }
  testWidgets('Journal settles at either endpoint and hands the gesture to its list', (tester) async {
    await _pumpWorkout(tester, video: true, exerciseIndex: 1, viewport: const Size(393, 852));
    final sheet = tester.widget<DraggableScrollableSheet>(find.byType(DraggableScrollableSheet));
    final controller = sheet.controller!;
    final dock = find.text('Tap to open log');
    final short = await tester.startGesture(tester.getCenter(dock));
    await short.moveBy(const Offset(0, -24));
    await tester.pump();
    await short.moveBy(const Offset(0, -56));
    await tester.pump(const Duration(milliseconds: 250));
    await short.up();
    await tester.pumpAndSettle();
    expect(controller.size, sheet.minChildSize);
    final drag = await tester.startGesture(tester.getCenter(dock));
    await drag.moveBy(const Offset(0, -30));
    await tester.pump();
    await drag.moveBy(const Offset(0, -140));
    await tester.pump();
    expect(controller.size, greaterThan(sheet.minChildSize));
    expect(controller.size, lessThan(1));
    await drag.moveBy(const Offset(0, -480));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(controller.size, 1);
    final header = tester.getTopLeft(find.text('WORKOUT LOG'));
    await tester.dragFrom(const Offset(190, 710), const Offset(0, -430));
    await tester.pumpAndSettle();
    expect(controller.size, 1);
    expect(tester.getTopLeft(find.text('WORKOUT LOG')), header);
    await tester.tap(find.byTooltip('Collapse to video'));
    await tester.pumpAndSettle();
    expect(controller.size, sheet.minChildSize);
    await tester.tap(dock);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(180, 210), const Offset(0, 400), 1400);
    await tester.pumpAndSettle();
    expect(controller.size, sheet.minChildSize);
    await tester.tap(dock);
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(190, 710), const Offset(0, -200));
    await tester.pumpAndSettle();
    final down = await tester.startGesture(const Offset(180, 200));
    for (var i = 0; i < 15; i++) {
      await down.moveBy(const Offset(0, 64));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await down.up();
    await tester.pumpAndSettle();
    expect(controller.size, sheet.minChildSize);
    await tester.tap(dock);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.size, sheet.minChildSize);
  }, skip: !_enabled);
  for (final (scenario, node, title, current, region) in const [
    ('active_exercise', '518:6280', 'Cat-cow', false, Rect.fromLTWH(16, 302, 361, 201)),
    ('active_exercise_current', '518:6389', 'Squat hold', true, Rect.fromLTWH(16, 1184, 361, 297)),
  ]) {
    testWidgets('Exercise card $scenario (Figma $node)', (tester) async {
      await _pumpWorkout(tester);
      final card = find.byWidgetPredicate((w) => w is UiKitActiveExerciseCard && w.title == title);
      expect(tester.getRect(card), region);
      expect(tester.widget<UiKitActiveExerciseCard>(card).current, current);
      final rowFinder = find.descendant(of: card, matching: find.byType(UiKitSetRow));
      final rows = tester.widgetList<UiKitSetRow>(rowFinder).toList();
      if (current) {
        expect(rows.map((r) => r.isCurrent), [true, false, false]);
        expect(rows.every((r) => !r.isDone && r.repetitions == 15), isTrue);
      } else {
        expect(rows, hasLength(1));
        expect((rows.single.isDone, rows.single.firstValue, rows.single.secondValue), (true, '45', '5'));
      }
      await expectUIKitGolden(find.byKey(_frame), scenario, region: region);
    }, skip: !_enabled);
  }
  testWidgets('active_superset (518:6314)', (tester) async {
    await _pumpWorkout(tester);
    final card = find.byType(UiKitActiveSuperset).first;
    final group = tester.widget<UiKitActiveSuperset>(card);
    expect((group.roundsLabel, group.skippedLabel), ('2 / 3 rounds', '1 skipped'));
    expect(group.exercises.map((e) => e.title), ['Romanian deadlift', 'Goblet squat']);
    expect(group.exercises.any((e) => e.current), isFalse);
    final region = tester.getRect(card);
    expect(region, const Rect.fromLTWH(16, 546, 361, 630));
    await expectUIKitGolden(find.byKey(_frame), 'active_superset', region: region);
  }, skip: !_enabled);
  for (final flat in [false, true]) {
    final scenario = flat ? 'workout_flat' : 'workout_styled';
    testWidgets('workout screen audit $scenario', (tester) async {
      await _pumpWorkout(tester);
      if (flat) await _flattenWorkoutSurfaces(tester);
      await expectUIKitGolden(find.byKey(_frame), scenario);
    }, skip: !_enabled);
  }
  for (final entry in _sceneRegions.entries) {
    testWidgets('${entry.key} at 393 × 2415', (tester) async {
      await _pumpWorkout(tester);
      await expectUIKitGolden(find.byKey(_frame), entry.key, region: entry.value);
    }, skip: !_enabled);
  }
  // Instances in Figma's workout-list frame 518:6249. The session contains
  // several rows of the same kind, so identify the exact row by its bounds too.
  for (final (scenario, node, top, number, done, skipped, current) in const [
    ('active_set_completed', '518:6376', 677.0, 1, true, false, false),
    ('active_set_skipped', '518:6378', 773.0, 3, false, true, false),
    ('active_set_current', '518:6410', 1278.0, 1, false, false, true),
    ('active_set_waiting', '518:6411', 1326.0, 2, false, false, false),
  ]) {
    testWidgets('UiKitSetRow $scenario (Figma $node)', (tester) async {
      await _pumpWorkout(tester);
      final region = Rect.fromLTWH(33, top, 327, 44);
      final atPosition = find
          .byType(UiKitSetRow)
          .evaluate()
          .where(
            (element) => tester.getRect(find.byWidget(element.widget)) == region,
          );
      expect(atPosition, hasLength(1), reason: 'Figma $node');
      final row = atPosition.single.widget as UiKitSetRow;
      expect(
        (row.number, row.isDone, row.isSkipped, row.isCurrent),
        (number, done, skipped, current),
        reason: '$scenario at $node',
      );
      await expectUIKitGolden(find.byKey(_frame), scenario, region: region);
    }, skip: !_enabled);
  }
  testWidgets('Workout geometry and current set move with the session', (tester) async {
    await _pumpWorkout(tester);
    expect(tester.getRect(find.byType(UiKitWorkoutProgress)), const Rect.fromLTWH(16, 124, 361, 97));
    expect(tester.getRect(find.byType(UiKitWorkoutScale)), const Rect.fromLTWH(16, 245, 361, 6));
    expect(tester.getRect(find.byType(UiKitActiveSuperset).first), const Rect.fromLTWH(16, 546, 361, 630));
    Finder current() => find.byWidgetPredicate((w) => w is UiKitSetRow && w.isCurrent);
    expect(current(), findsOneWidget);
    expect(tester.getRect(current()), const Rect.fromLTWH(33, 1278, 327, 44));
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
  for (final name in [
    'active_scrolled_full',
    'list_finish',
    'list_duplicate',
    'active_scrolled_full_flat',
    'list_finish_flat',
    'list_duplicate_flat',
  ]) {
    testWidgets(name, (tester) async {
      await _pumpWorkout(tester, viewport: const Size(393, 852), nativeChrome: true, darkStatus: true);
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      scroll.jumpTo(1023);
      await tester.pumpAndSettle();
      if (name.startsWith('list_finish')) {
        showWorkoutFinishSheet(tester.element(find.byType(WorkoutListView)), 2);
        await tester.pumpAndSettle();
        expect(find.text('2 SETS NOT LOGGED'), findsOneWidget);
      }
      if (name.endsWith('_flat')) await flattenWorkoutCapture(tester, compactHeader: true);
      await expectUIKitGolden(find.byKey(_frame), name, folder: 'pages/WorkoutListView');
    }, skip: !_enabled);
  }
  for (final (name, region) in [
    ('active_compact_header', const Rect.fromLTWH(0, 44, 393, 97)),
    ('active_scrolled', const Rect.fromLTWH(0, 44, 393, 774)),
  ]) {
    testWidgets(name, (tester) async {
      await _pumpWorkout(tester, viewport: const Size(393, 852));
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      scroll.jumpTo(1023);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(UiKitWorkoutScale)), const Rect.fromLTWH(20, 121, 353, 4));
      expect(tester.getSize(find.byTooltip('Back')), const Size(44, 44));
      expect(find.text('5 / 17 sets'), findsOneWidget);
      await expectUIKitGolden(find.byKey(_frame), name, region: region);
    }, skip: !_enabled);
  }

  testWidgets('Header follows the scroll offset and expands again', (tester) async {
    await _pumpWorkout(tester, viewport: const Size(393, 852));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    Rect scale() => tester.getRect(find.byType(UiKitWorkoutScale));
    final expanded = scale();
    scroll.jumpTo(67);
    await tester.pump();
    expect(scale().height, closeTo(5, .01));
    scroll.jumpTo(300);
    await tester.pump();
    final pinned = scale();
    scroll.jumpTo(650);
    await tester.pump();
    expect(scale(), pinned);
    scroll.jumpTo(0);
    await tester.pump();
    expect(scale(), expanded);
  }, skip: !_enabled);
  testWidgets('Workout list scrolls to cool down on a compact phone', (tester) async {
    await _pumpWorkout(tester, viewport: const Size(320, 720));
    await tester.scrollUntilVisible(
      find.text('Stretching'),
      400,
      scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('2 min × 3'), findsOneWidget);
    expect(find.text('FINISH'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: !_enabled);
  // Head of Cat-cow, Figma 518:6282. Capture only the 327 × 48 header.
  final thumbnail = FileImage(File('test/uikit/fixtures/cat_cow.png'));
  _golden(
    'active_exercise_head',
    '518:6282',
    const Size(327, 60),
    UiKitActiveExerciseCard(
      insideGroup: true,
      title: 'Cat-cow',
      image: thumbnail,
      log: const SizedBox.shrink(),
      onActions: () {},
    ),
    image: thumbnail,
    background: const Color(0xff18150f),
    region: const Rect.fromLTWH(0, 0, 327, 48),
  );
  testWidgets('active_exercise_head_scene (518:6282)', (tester) async {
    await _pumpWorkout(tester);
    final item = find.ancestor(of: find.text('Cat-cow').first, matching: find.byType(UiKitExerciseItem));
    final region = tester.getRect(item);
    expect(region, const Rect.fromLTWH(33, 319, 327, 48));
    await expectUIKitGolden(find.byKey(_frame), 'active_exercise_head_scene', region: region);
  }, skip: !_enabled);
  // Figma 518:6314, children hidden, on the workout canvas color.
  _golden(
    'superset_surface',
    '518:6314',
    const Size(361, 630),
    const UiKitGradientSurface(radius: 24, child: SizedBox.expand()),
    background: const Color(0xff0c0a07),
  );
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
}

void _golden(String name, String id, Size size, Widget scene, {Color? background, ImageProvider? image, Rect? region}) {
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
    await expectUIKitGolden(find.byKey(_frame), name, region: region);
  }, skip: !_enabled);
}

class _ActiveWorkoutGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
