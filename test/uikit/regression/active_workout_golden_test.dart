import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/active_workout_scene.dart';
import '../scenes/overview_design_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final compact in [false, true]) {
    final scenario = compact ? 'active_scrolled' : 'active_list';
    testWidgets('Active workout list $scenario', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('active_workout_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = compact ? activeScrolledSize : activeListSize;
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
      final scene = await tester.runAsync(() => activeWorkoutScene(photos));
      const key = ValueKey('active-workout');
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: scene!),
        ),
      );
      await tester.pumpAndSettle();
      if (compact) await scrollWorkout(tester);
      final root = find.byKey(key);
      await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutPage/$scenario.png'));
      if (!compact) {
        await compareComponents(tester, root, [
          (find.byType(UiKitActiveExerciseCard).first, 'UiKitActiveExerciseCard/warmup'),
          (find.byType(UiKitActiveSuperset).first, 'UiKitActiveSuperset/first'),
          for (final (key, status) in [
            ('cat_cow:cat_cow-0', 'done'),
            ('goblet:goblet-2', 'skipped'),
            ('squat_hold:squat_hold-0', 'current'),
            ('squat_hold:squat_hold-1', 'future'),
          ])
            (find.byKey(ValueKey(key)), 'UiKitSetRow/$status'),
        ]);
      } else {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 1300));
        await tester.pumpAndSettle();
        expect(tester.widget<UiKitWorkoutProgress>(find.byType(UiKitWorkoutProgress)).collapse, 0);
      }
    });
  }
}
