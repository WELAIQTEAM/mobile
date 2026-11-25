import 'package:fitai/gen/fonts.gen.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/rendering.dart';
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

import 'package:dartz/dartz.dart' show Right;
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:go_router/go_router.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_page.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';

import 'fixtures/home_progress_scene.dart';
import 'local_uikit_goldens.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frameKey = Key('home-golden-frame');
const _families = {
  FontFamily.onest,
  FontFamily.firaSansExtraCondensed,
  FontFamily.barlowCondensed,
  FontFamily.sora,
  'MaterialIcons',
};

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

  for (final done in [false, true]) {
    for (final flat in [false, true]) {
      final scenario = 'home_${done ? 'done' : 'ready'}${flat ? '_flat' : ''}';
      testWidgets(scenario, (tester) async {
        final vm = _HomeScene(done: done);
        getIt.registerFactoryParam<HomeViewModel, HomeInitialParams, dynamic>((_, _) => vm);
        addTearDown(() => getIt.unregister<HomeViewModel>());
        await tester.pumpWidget(MaterialApp(theme: fitTheme(), home: const SizedBox()));
        final context = tester.element(find.byType(SizedBox).last);
        await tester.runAsync(() => precacheImage(Assets.home.coach.provider(), context));
        await pumpAuditPage(
          tester,
          page: const HomePage(initialParams: HomeInitialParams()),
          size: Size(393, done ? 1658 : 2106),
          navigationIndex: 0,
        );
        expect(find.text(done ? 'DONE TODAY' : 'REVIEW WORKOUT'), findsOneWidget);
        if (!done) {
          expect(find.text('Warm-up'), findsOneWidget);
          expect(find.text('4 × 8'), findsOneWidget);
        }
        if (flat) await flattenAuditPanels(tester, 4);
        await expectUIKitGolden(find.byKey(auditFrame), scenario, folder: 'pages/HomePage');
        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }
  for (final scenario in ['home_loading', 'home_retry', 'home_empty', 'home_all_workouts', 'home_collapsed']) {
    testWidgets(scenario, (tester) async {
      final vm = _HomeScene(done: false);
      final ready = vm.state as HomePresentationViewState;
      vm.state = switch (scenario) {
        'home_loading' => ready.copyWith(loadResult: const FutureResult.pending()),
        'home_retry' => ready.copyWith(loadResult: const FutureResult.rejected(null)),
        'home_empty' => ready.copyWith(
          loadResult: const FutureResult.success(Right(HomeContent(workouts: []))),
        ),
        _ => ready,
      };
      getIt.registerFactoryParam<HomeViewModel, HomeInitialParams, dynamic>((_, _) => vm);
      addTearDown(() => getIt.unregister<HomeViewModel>());
      await pumpAuditPage(
        tester,
        page: const HomePage(initialParams: HomeInitialParams()),
        size: const Size(393, 852),
        navigationIndex: 0,
        animating: scenario == 'home_loading',
      );
      if (scenario == 'home_all_workouts') {
        final context = tester.element(find.byType(HomePage));
        HomeNavigator(
          AppNavigator(GoRouter.of(context)),
        ).chooseWorkout([...vm.state.recommendedWorkouts, ...vm.state.otherWorkouts]);
        await tester.pumpAndSettle();
      } else if (scenario == 'home_collapsed') {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -1400));
        await tester.pumpAndSettle();
      }
      await expectUIKitGolden(find.byKey(auditFrame), scenario, folder: 'pages/HomePage');
      await tester.pumpWidget(const SizedBox());
    }, skip: !_enabled || !autoUpdateGoldenFiles);
  }
  testWidgets('home_nav_flat (518:5715)', (tester) async {
    const navFrame = Key('flat-navigation');
    await _pumpGolden(tester, const Size(393, 87), () => RepaintBoundary(key: navFrame, child: homeNavigation()));
    final nav = find.byType(UiKitBottomNavigation);
    final labels = find.descendant(of: nav, matching: find.byType(Text));
    final before = [for (final element in labels.evaluate()) tester.getRect(find.byWidget(element.widget))];
    final ink = find.descendant(of: nav, matching: find.byWidgetPredicate((w) => w is Ink && w.decoration != null));
    expect(ink, findsOneWidget);
    final element = ink.evaluate().single;
    final active = element.widget as Ink;
    // The selected material retains its pill clip and all of its production children.
    element.owner!.buildScope(
      element,
      () => element.update(
        Ink(
          key: active.key,
          padding: active.padding,
          width: active.width,
          height: active.height,
          color: const Color(0xff322c24),
          child: active.child,
        ),
      ),
    );
    await tester.pump();
    final blur = find.descendant(of: nav, matching: find.byType(BackdropFilter));
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    // Normalize the base fill along with the gradients for the flat reference.
    final fill = tester.widget<BackdropFilter>(blur).child! as ColoredBox;
    final fillElement = tester.element(find.byWidget(fill));
    final flatFill = ColoredBox(color: UiKitTheme.of(fillElement).navigationSurface, child: fill.child);
    fillElement.owner!.buildScope(fillElement, () => fillElement.update(flatFill));
    final boxes = find.descendant(of: nav, matching: find.byType(DecoratedBox));
    for (final item in boxes.evaluate()) {
      final box = item.renderObject! as RenderDecoratedBox;
      final decoration = box.decoration as BoxDecoration;
      if (decoration.boxShadow != null) box.decoration = const BoxDecoration();
      if (decoration.gradient != null) box.decoration = const BoxDecoration(color: Color(0xff18150f));
    }
    final rims = find.descendant(
      of: nav,
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.foregroundPainter != null && (w.child is Container || w.child is InkWell),
      ),
    );
    expect(rims, findsNWidgets(2));
    for (final item in rims.evaluate()) {
      (item.renderObject! as RenderCustomPaint).foregroundPainter = null;
    }
    await tester.pump();
    expect([for (final element in labels.evaluate()) tester.getRect(find.byWidget(element.widget))], before);
    expect(tester.getRect(blur), const Rect.fromLTWH(16, 8, 361, 64));
    await expectUIKitGolden(
      find.byKey(navFrame),
      'home_nav_flat',
      folder: 'components/UiKitBottomNavigation',
      region: const Rect.fromLTWH(16, 8, 361, 64),
    );
    if (!autoUpdateGoldenFiles) {
      const prefix = 'test/uikit/.goldens/components/UiKitBottomNavigation/home_nav_flat';
      final comparison = (await tester.runAsync(
        () => GoldenFileComparator.compareLists(
          File('${prefix}_flutter.png').readAsBytesSync(),
          File('${prefix}_regression.png').readAsBytesSync(),
        ),
      ))!;
      try {
        expect(comparison.passed, isTrue, reason: comparison.error);
      } finally {
        comparison.dispose();
      }
    }
  }, skip: !_enabled);
  // Figma 518:5625 at 1×, including the selected day's shadow.
  testWidgets('home_week_isolated', (tester) async {
    await _pumpGolden(tester, const Size(393, 142), week);
    await expectUIKitGolden(find.byKey(_frameKey), 'home_week_isolated');
  }, skip: !_enabled);
  // Today card · Done, Figma 700:52099 at 1×.
  testWidgets('home_completed', (tester) async {
    await _pumpGolden(tester, const Size(361, 102), completedWorkoutCardPreview);
    await expectUIKitGolden(find.byKey(_frameKey), 'home_completed');
  }, skip: !_enabled);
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
    expect(tester.getRect(find.byType(HomeFeaturedWorkoutCard)), const Rect.fromLTWH(16, 798, 361, 581));
    expect(textRect('ALSO AVAILABLE').topLeft, const Offset(16, 1411));
    for (var i = 0; i < 3; i++) {
      expect(tester.getRect(find.byType(UiKitWorkoutCard).at(i)), Rect.fromLTWH(16, 1457 + i * 96, 361, 88));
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
  // 393 × 2106 Figma frame 518:5600 with the 246 px Program section omitted.
  // Native status and home indicators are drawn by the OS outside Flutter.
  const regions = {
    'home_screen': Rect.fromLTWH(0, 44, 393, 1801),
    'home_header': Rect.fromLTWH(0, 44, 393, 518),
    'home_week': Rect.fromLTWH(0, 594, 393, 142),
    'home_days': Rect.fromLTWH(16, 628, 361, 108),
    'home_workouts': Rect.fromLTWH(0, 752, 393, 985),
    'home_featured': Rect.fromLTWH(16, 798, 361, 581),
    'available_card': Rect.fromLTWH(16, 1457, 361, 88),
    'home_nav': Rect.fromLTWH(0, 1767, 393, 78),
  };
  for (final entry in regions.entries) {
    testWidgets(entry.key, (tester) async {
      await _pumpGolden(tester, const Size(393, 1860), homeScreen, image: Assets.home.coach.provider());
      await expectUIKitGolden(find.byKey(_frameKey), entry.key, region: entry.value);
    }, skip: !_enabled);
  }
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
  blur: false,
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
  hasWorkout: (d) => d.day == 9,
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
  actionLabel: 'REVIEW WORKOUT',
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

class _HomeScene extends Fake implements HomeViewModel {
  _HomeScene({required bool done}) {
    const names = [
      'Cat-cow',
      'Romanian deadlift',
      'Hip thrust',
      'Bulgarian split squat',
      'Cable kickback',
      'Lying leg curl',
      'Abductor machine',
      'Standing calf raise',
    ];
    List<Exercise> exercises(int count) => [
      for (var i = 0; i < count; i++)
        Exercise(id: '$i', name: names[i % names.length], measurementType: 'reps', categoryId: 1, muscles: const []),
    ];
    final featured = Workout(
      id: 'legs',
      title: 'Legs & glutes',
      status: done ? 'finished' : 'scheduled',
      plan: [
        for (final (index, prescription) in [
          (1, 0),
          (4, 8),
          (4, 10),
          (3, 10),
          (3, 12),
          (3, 12),
          (3, 15),
          (3, 15),
        ].indexed)
          PlannedExercise(
            id: 'planned$index',
            exerciseId: '$index',
            position: index,
            sets: [
              for (var j = 0; j < prescription.$1; j++)
                PlannedSet(
                  id: '$index-$j',
                  position: j,
                  kind: index == 0 ? 'warmup' : 'working',
                  minReps: index == 0 ? null : prescription.$2,
                ),
            ],
          ),
      ],
      scheduledDate: today,
      startedAt: done ? today : null,
      finishedAt: done ? today.add(const Duration(minutes: 52)) : null,
      exercises: exercises(8),
    );
    final upcoming = [
      for (final (offset, title, count) in [
        (2, 'Upper body push', 7),
        (4, 'Full body power', 9),
        (7, 'Legs & glutes', 8),
      ])
        WorkoutSummary(
          id: 'next$offset',
          title: title,
          status: 'scheduled',
          scheduledDate: today.add(Duration(days: offset)),
          exercises: exercises(count),
        ),
    ];
    state = HomePresentationViewState(
      calendarStart: DateTime(2025, 6, 9),
      selectedDate: today,
      createResult: const FutureResult.empty(),
      loadResult: FutureResult.success(Right(HomeContent(workouts: [featured, ...upcoming]))),
      completedStats: const {'legs': (volume: 4320, personalBests: 2)},
    );
  }
  @override
  final today = DateTime(2025, 6, 10);
  @override
  late HomeViewState state;
  @override
  Stream<HomeViewState> get stream => const Stream.empty();
  @override
  void initialize() {}
  @override
  Future<void> close() async {}
}
