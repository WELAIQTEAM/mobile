import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Workout overview at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('overview_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = overviewSize;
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
    final scene = overviewDesignScene(photos);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('overview'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(
        [
          Assets.workout.overviewFigma.provider(),
          ...photos.values,
        ].map((image) => precacheImage(image, tester.element(find.byWidget(scene)))),
      ),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('overview'));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutOverviewPage/overview.png'));
    await compareComponents(tester, root, [
      (find.byType(UiKitExerciseCard).first, 'UiKitExerciseCard/single'),
      (find.byType(UiKitOverviewSuperset).first, 'UiKitOverviewSuperset/first_superset'),
      (find.byType(WorkoutActionButton).first, 'WorkoutActionButton/start'),
      (find.byType(WorkoutActionButton).last, 'WorkoutActionButton/overview_add'),
    ]);
    tester.view.physicalSize = const Size(393, 852);
    await tester.pumpAndSettle();
    expect(find.text('ADD EXERCISE'), findsOneWidget);
    final start = find.byType(WorkoutActionButton).first;
    final add = find.byType(WorkoutActionButton).last;
    final addInk = find.descendant(of: add, matching: find.byType(InkWell));
    expect(tester.widget<InkWell>(addInk).onTap, isNull);
    final addBounds = tester.getRect(add);
    final bounds = tester.getRect(start);
    final back = find.byTooltip('Back');
    final backBounds = tester.getRect(back);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    expect(tester.getRect(find.byType(CustomScrollView)).bottom, greaterThan(addBounds.bottom));
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.widget<AppBar>(find.byType(AppBar)).title, isNull);
    expect(tester.getRect(back), backBounds);
    expect(tester.getRect(start), bounds);
    expect(tester.getRect(add), addBounds);
    expect(tester.getRect(find.byType(UiKitExerciseCard).last).bottom, lessThan(bounds.top));
  });
}
