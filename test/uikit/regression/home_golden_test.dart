import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'design_golden_binding.dart';

import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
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
  setUpAll(() async {
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  testWidgets('This week fits Monday through Sunday across the year boundary', (tester) async {
    final monday = DateTime(2025, 12, 29);
    DateTime? selected;
    var monthTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: HomeWeekCalendar(
                start: monday,
                selected: monday,
                today: monday,
                markersForDay: (_) => (planned: false, done: false),
                onSelected: (date) => selected = date,
                onSeeMonth: () => monthTaps++,
              ),
            ),
          ),
        ),
      ),
    );
    final days = tester.widgetList<CalendarDayItem>(find.byType(CalendarDayItem)).toList();
    expect(days.map((day) => day.day), ['29', '30', '31', '1', '2', '3', '4']);
    expect(days.first.weekday, 'MON');
    await tester.tap(find.text('SUN'));
    expect(selected, DateTime(2026, 1, 4));
    await tester.tap(find.text('See month'));
    expect(monthTaps, 1);
  });

  testWidgets('Short program titles keep the meta chips below the cover', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = homeDesignSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: HomeProgramHeader(
            insets: const EdgeInsets.only(top: 44),
            loaded: true,
            onAdd: () {},
            program: TrainingProgram(
              id: 'short',
              title: 'Program',
              status: 'active',
              startDate: DateTime(2026),
              durationWeeks: 12,
              phases: const [],
              counts: (total: 32, finished: 0, skipped: 0),
            ),
          ),
        ),
      ),
    );
    final chip = find.ancestor(of: find.text('12 weeks'), matching: find.byType(UiKitGradientSurface));
    expect(tester.getTopLeft(chip).dy, 486);
  });

  for (final active in [false, true]) {
    testWidgets('Home at the design viewport (active: $active)', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('home_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = active ? homeActiveDesignSize : homeDesignSize;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: const ValueKey('home'),
            child: HomeDesignScene(active: active),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(Assets.home.coach.provider(), tester.element(find.byType(HomeDesignScene))),
      );
      await tester.pumpAndSettle();
      final aiTab = find.ancestor(of: find.text('AI agents'), matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(aiTab).onTap, isNull);
      expect(find.text('Journal'), findsNothing);
      expect(find.text('ALSO AVAILABLE'), findsOneWidget);
      expect(find.text('All workouts'), findsNothing);
      for (final label in ['12 weeks', '3 × per week']) {
        final chip = find.ancestor(of: find.text(label), matching: find.byType(UiKitGradientSurface));
        expect(tester.widget<UiKitGradientSurface>(chip).blur, isFalse);
        expect(tester.getSize(chip).height, 33);
        if (!active) expect(tester.getTopLeft(chip).dy, 486);
      }
      final root = find.byKey(const ValueKey('home'));
      if (active) {
        expect(find.text('RESUME'), findsOneWidget);
        expect(find.text('RESUME WORKOUT'), findsOneWidget);
        expect(find.text('Now'), findsOneWidget);
        await expectLater(root, matchesGoldenFile('goldens/pages/HomePage/home_active.png'));
        return;
      }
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
}
