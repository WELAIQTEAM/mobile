import 'design_golden_binding.dart';

import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../scenes/home_design_scene.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Home at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('home_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = homeDesignSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: RepaintBoundary(key: ValueKey('home'), child: HomeDesignScene()),
      ),
    );
    await tester.runAsync(
      () => precacheImage(Assets.home.coach.provider(), tester.element(find.byType(HomeDesignScene))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('home'));
    await expectLater(root, matchesGoldenFile('goldens/pages/HomePage/home.png'));
    await compareComponents(tester, root, [
      (find.byType(HomeProgramHeader), 'HomeProgramHeader/program_header'),
      (find.byType(HomeWeekCalendar), 'HomeWeekCalendar/week'),
      (find.byType(HomeFeaturedWorkoutCard), 'HomeFeaturedWorkoutCard/today'),
      (find.byType(UiKitWorkoutCard).first, 'UiKitWorkoutCard/available_workout'),
      (find.byType(UiKitBottomNavigation), 'UiKitBottomNavigation/workout_selected'),
    ]);
  });
}
