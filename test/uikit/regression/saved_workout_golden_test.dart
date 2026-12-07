import 'package:fitai/features/journal/details/journal_share_view.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../scenes/home_design_scene.dart';
import '../scenes/saved_workout_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final home in [false, true]) {
    final name = home ? 'HomePage/home_done' : 'WorkoutJournalDetailsPage/share';
    testWidgets(name, (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('saved_workout_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = home ? homeDoneDesignSize : const Size(393, 852);
      addTearDown(tester.view.reset);
      var closed = false;
      final key = ValueKey(name);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: key,
            child: home ? const HomeDesignScene(completed: true) : savedWorkoutScene(onDone: () => closed = true),
          ),
        ),
      );
      final image = home ? Assets.home.coach : Assets.workout.sharePhoto;
      await tester.runAsync(() => precacheImage(image.provider(), tester.element(find.byKey(key))));
      await tester.pumpAndSettle();
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/$name.png'));
      if (home) {
        expect(find.text('DONE TODAY'), findsOneWidget);
        expect(find.text('All workouts'), findsOneWidget);
      } else {
        await tester.tap(find.text('Stats'));
        await tester.pump();
        expect(tester.widget<JournalShareCard>(find.byType(JournalShareCard)).style, JournalCardStyle.stats);
        await tester.tap(find.text('DONE'));
        expect(closed, isTrue);
      }
    });
  }
}
