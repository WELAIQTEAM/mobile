import 'dart:convert';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/home/home/home_screen_layout.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/uikit/uikit.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';

import 'local_uikit_goldens.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frameKey = Key('home-golden-frame');
const _families = {'BarlowCondensed', 'RobotoCondensed', 'Sora', 'Manrope', 'MaterialIcons'};

void main() {
  if (_enabled) _HomeGoldenBinding();

  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      if (!_families.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });

  testWidgets('home_screen geometry at the Figma frame size', (tester) async {
    await _pumpGolden(tester, const Size(393, 1860), homeScreen, image: Assets.home.coach.provider());
    Rect textRect(String value) => tester.getRect(find.text(value).hitTestable().first);
    expect(textRect('YOUR PROGRAM · WEEK 1 OF 12').topLeft, const Offset(16, 275));
    expect(textRect('FULL BODY\nSTRENGTH').topLeft, const Offset(16, 303));
    expect(
      textRect(
        'A structured program with exercises and a plan. Follow it weekly and we will tailor it to your progress.',
      ),
      const Rect.fromLTWH(16, 443, 361, 72),
    );
    final chips = find.byType(UiKitChip).hitTestable();
    final firstChip = tester.getRect(chips.at(0));
    expect(firstChip.topLeft, const Offset(16, 527));
    expect(firstChip.height, 33);
    for (var i = 1; i < 3; i++) {
      expect(tester.getRect(chips.at(i)).left - tester.getRect(chips.at(i - 1)).right, 8);
    }
    expect(textRect('THIS WEEK').topLeft, const Offset(16, 594));
    expect(tester.getRect(find.byType(ListView)).top, 644);
    expect(tester.getRect(find.byType(ListView)).height, 76);
    expect(textRect('TODAY').topLeft, const Offset(16, 752));
    expect(tester.getRect(find.byType(HomeFeaturedWorkoutCard)), const Rect.fromLTWH(16, 798, 361, 585));
    expect(textRect('ALSO AVAILABLE').topLeft, const Offset(16, 1415));
    for (var i = 0; i < 3; i++) {
      expect(tester.getRect(find.byType(UiKitWorkoutCard).at(i)), Rect.fromLTWH(16, 1461 + i * 96, 361, 88));
    }
    final bar = find.descendant(of: find.byType(UiKitBottomNavigation), matching: find.byType(UiKitBlurredSurface));
    expect(tester.getRect(bar), const Rect.fromLTWH(16, 1781, 361, 64));
  }, skip: !_enabled);
  testWidgets('home_screen scroll on a phone with system insets', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
    addTearDown(tester.view.resetPadding);
    await _pumpGolden(tester, const Size(393, 852), homeScreen, image: Assets.home.coach.provider());
    expect(tester.getTopLeft(find.text('THIS WEEK')), const Offset(16, 594));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1800));
    await tester.pumpAndSettle();
    expect(find.text('FULL BODY STRENGTH').hitTestable(), findsOneWidget);
    final lastCard = tester.getRect(find.byType(UiKitWorkoutCard).last);
    final bar = tester.getRect(
      find.descendant(of: find.byType(UiKitBottomNavigation), matching: find.byType(UiKitBlurredSurface)),
    );
    expect(bar.bottom, 852 - 34);
    expect(bar.top - lastCard.bottom, 40);
  }, skip: !_enabled);
  _golden('home_screen', const Size(393, 1860), homeScreen, image: Assets.home.coach.provider());

  // Figma 628:15797 (section), 628:15801 (dates).
  _golden('home_week', const Size(393, 142), week);
  // The dates export includes the selected pill's shadow, 16 px above and below.
  _golden(
    'home_days',
    const Size(361, 108),
    () => OverflowBox(
      minWidth: 393,
      maxWidth: 393,
      minHeight: 142,
      maxHeight: 142,
      child: Transform.translate(offset: const Offset(0, -17), child: week()),
    ),
  );
  _golden(
    'home_workouts', // 628:15812
    const Size(393, 989),
    () => CustomScrollView(
      slivers: [
        workoutSections(),
      ],
    ),
  );
  _golden('home_featured', const Size(361, 585), featured); // 628:15816
  _golden('available_card', const Size(361, 88), () => available(0)); // 628:15865
  _golden(
    'home_nav', // 628:15887
    const Size(393, 93),
    () => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: homeNavigation(),
    ),
  );
}

Widget homeScreen() => Scaffold(
  extendBody: true,
  bottomNavigationBar: homeNavigation(),
  body: UiKitScaffold(
    bodyBuilder: (context, insets) =>
        HomeScreenLayout(insets: insets, calendar: week(), workouts: [workoutSections()], onRefresh: () async {}),
  ),
);

Widget homeNavigation() => UiKitBottomNavigation(
  selectedIndex: 0,
  onSelected: (_) {},
  destinations: const [
    UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
    UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
    UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
    UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
  ],
);

Widget week() => HomeWeekCalendar(
  start: DateTime(2025, 6, 9),
  selected: DateTime(2025, 6, 10),
  today: DateTime(2025, 6, 10),
  hasWorkout: (d) => [9, 10, 11, 13].contains(d.day),
  onSelected: (_) {},
);

Widget featured() => HomeFeaturedWorkoutCard(
  tag: 'TUE · RECOMMENDED',
  title: 'LEGS & GLUTES',
  summary: '50 min · 8 exercises · Gym',
  exercises: const [
    (name: 'Cat-cow', detail: 'Warm-up'),
    (name: 'Romanian deadlift', detail: '4 × 8'),
    (name: 'Hip thrust', detail: '4 × 10'),
    (name: 'Bulgarian split squat', detail: '3 × 10 / leg'),
    (name: 'Cable kickback', detail: '3 × 12'),
    (name: 'Lying leg curl', detail: '3 × 12'),
    (name: 'Abductor machine', detail: '3 × 15'),
    (name: 'Standing calf raise', detail: '3 × 15'),
  ],
  actionLabel: 'START WORKOUT',
  onPressed: () {},
);

Widget workoutSections() => HomeWorkoutSections(
  featuredCount: 1,
  availableCount: 3,
  featuredBuilder: (_, _) => featured(),
  availableBuilder: (_, i) => available(i),
  onAllWorkouts: () {},
);

Widget available(int index) => UiKitWorkoutCard(
  day: ['Thu', 'Sat', 'Next Tue'][index],
  title: ['Upper body push', 'Full body power', 'Legs & glutes'][index],
  summary: ['45 min · 7 exercises', '55 min · 9 exercises', '50 min · 8 exercises'][index],
  onTap: () {},
);

void _golden(String name, Size size, Widget Function() component, {ImageProvider? image}) {
  testWidgets(name, (tester) async {
    await _pumpGolden(tester, size, component, image: image);
    await expectUIKitGolden(find.byKey(_frameKey), name);
  }, skip: !_enabled);
}

Future<void> _pumpGolden(WidgetTester tester, Size size, Widget Function() component, {ImageProvider? image}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (image != null) {
    await tester.pumpWidget(MaterialApp(theme: fitTheme(), home: const SizedBox()));
    final context = tester.element(find.byType(SizedBox).last);
    await tester.runAsync(() => precacheImage(image, context));
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: fitTheme(),
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: _frameKey,
        child: Scaffold(
          body: SizedBox(width: double.infinity, child: component()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _HomeGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
