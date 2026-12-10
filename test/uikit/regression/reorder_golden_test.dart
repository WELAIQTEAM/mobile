import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import '../scenes/reorder_design_scene.dart';
import '../scenes/reorder_drop_check.dart';
import 'design_golden_binding.dart';

import 'package:fitai/features/workouts/workout_reorder/workout_reorder_layout.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  test('Undo repeated splits uses row IDs for duplicate catalog exercises', verifyRepeatedSplits);
  testWidgets('Workout reorder at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('reorder_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = reorderSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final moves = <List<int>>[];
    final scene = reorderDesignScene(
      photos,
      onReorder: (from, to) => moves.add([from, to]),
      onMoveWithinSuperset: (group, from, to) => moves.add([group, from, to]),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('reorder'),
        child: MaterialApp(debugShowCheckedModeBanner: false, home: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((image) => precacheImage(image, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('reorder'));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutReorderPage/reorder.png'));
    await compareComponents(tester, root, [
      (find.byType(UiKitExerciseCard).first, 'UiKitExerciseCard/reorder'),
      (find.byType(UiKitOverviewSuperset).first, 'UiKitOverviewSuperset/reorder'),
      (find.byType(UiKitButton), 'UiKitButton/reorder_save'),
    ]);
    final inner = await tester.startGesture(tester.getCenter(find.text('A2')));
    await inner.moveBy(const Offset(0, -2));
    await tester.pump();
    for (var i = 0; i < 11; i++) {
      await inner.moveBy(const Offset(0, -8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // During the swap both outlines stay at their final size and positions.
    final canvas = TestRecordingCanvas();
    for (final element
        in find.byWidgetPredicate((w) => w is CustomPaint && w.child is ReorderableListView).evaluate()) {
      final paint = element.widget as CustomPaint;
      paint.foregroundPainter!.paint(canvas, element.size!);
    }
    final fills = canvas.invocations.map((c) => c.invocation).where((c) => c.memberName == #drawRRect);
    expect(fills.length, 2);
    for (final fill in fills) {
      final outline = fill.positionalArguments[0] as RRect;
      expect(outline.height, closeTo(70.5, .01));
      expect(outline.top, anyOf(closeTo(.75, .01), closeTo(80.75, .01)));
      expect((fill.positionalArguments[1] as Paint).color.a, inExclusiveRange(0, .16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutReorderPage/drag_inner.png'));
    await inner.up();
    await tester.pumpAndSettle();
    expect(moves, [
      [1, 1, 0],
    ]);
    final groupGrip = find.bySemanticsLabel('Move in workout').at(2);
    final outer = await tester.startGesture(tester.getCenter(groupGrip));
    await outer.moveBy(const Offset(0, -2));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await outer.moveBy(const Offset(0, -8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutReorderPage/drag_outer.png'));
    await outer.up();
    await tester.pumpAndSettle();
    expect(moves.last, [2, 1]);
    final whole = await tester.startGesture(tester.getCenter(find.bySemanticsLabel('Move in workout').at(1)));
    for (var i = 0; i < 16; i++) {
      await whole.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await whole.up();
    await tester.pumpAndSettle();
    expect(moves.last, [1, 2]);
    final canceled = await tester.startGesture(tester.getCenter(find.text('A1')));
    for (var i = 0; i < 12; i++) {
      await canceled.moveBy(const Offset(0, 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await canceled.cancel();
    await tester.pumpAndSettle();
    expect(moves.length, 3);
    expect(find.text('A1'), findsOneWidget);
    tester.view.physicalSize = reorderViewportSize;
    await tester.pumpAndSettle();
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutReorderPage/reorder_viewport.png'));
    final toolbarLabel = find.text('LEGS & GLUTES · 7 EXERCISES');
    final top = tester.getRect(toolbarLabel);
    final button = tester.getRect(find.byType(UiKitButton));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.getRect(toolbarLabel), top);
    expect(tester.getRect(find.byType(UiKitButton)), button);
    expect(tester.getRect(find.text('Stretching')).bottom, lessThan(button.top));
  });
  testWidgets('Split destination and Undo panel match their captures', (tester) async {
    final comparator = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('reorder_golden_test.dart');
    addTearDown(() => goldenFileComparator = comparator);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 1048);
    addTearDown(tester.view.reset);
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final scene = splitDesignScene(photos);
    const key = ValueKey('split');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(debugShowCheckedModeBanner: false, home: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((image) => precacheImage(image, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    final drag = await pullSupersetRow(tester, 'B2');
    await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutReorderPage/split.png'));
    await drag.up();
    await tester.pumpAndSettle();
    await compareComponents(tester, find.byKey(key), [
      (find.ancestor(of: find.text('Undo'), matching: find.byType(Material)).first, 'WorkoutReorder/split_undo'),
    ]);
  });
  testWidgets('Pull out, cancel, split and undo', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = reorderSize;
    addTearDown(tester.view.reset);
    await verifyReorderDrops(tester, split: true);
  });
  testWidgets('Committed drops keep group membership and enable Save', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = reorderSize;
    addTearDown(tester.view.reset);
    await verifyReorderDrops(tester);
    tester.view.physicalSize = reorderViewportSize;
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    final before = scroll.pixels;
    final workout = find.byType(WorkoutReorderLayout);
    final state = tester.widget<WorkoutReorderLayout>(workout).state;
    await tester.dragFrom(tester.getCenter(find.text('Squat hold')), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(scroll.pixels, greaterThan(before));
    expect(tester.widget<WorkoutReorderLayout>(workout).state, same(state));
  });
}
