import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';
import 'dart:convert';
import 'dart:io';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/uikit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';
import 'workout_screen_chrome.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frame = Key('frame');

void main() {
  if (_enabled) _WorkoutGoldenBinding();

  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false, warmUpMode: GlassWarmUpMode.never);
  });

  testWidgets('Action sheet scrolls and returns the selected enabled action', (tester) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: fitTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showUiKitActionSheet<int>(
                  context: context,
                  header: const Text('Actions'),
                  actions: [
                    for (var i = 0; i < 20; i++)
                      UiKitSheetAction(
                        value: i,
                        label: 'Action $i',
                        enabled: i != 0,
                        iconAsset: Assets.uikit.iconActionReorder.path,
                      ),
                  ],
                );
              },
              child: const Text('Open sheet'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action 0'));
    await tester.pumpAndSettle();
    expect(find.byType(UiKitActionSheet<int>), findsOneWidget);

    await tester.ensureVisible(find.text('Action 19'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action 19'));
    await tester.pumpAndSettle();
    expect(selected, 19);

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(find.byType(UiKitActionSheet<int>), findsNothing);
  }, skip: !_enabled);

  testWidgets('overview_screen scroll keeps both actions above the system inset', (tester) async {
    await _pumpScene(tester, const Size(393, 852), _overview, images: _overviewImages, hero: true);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1350));
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final last = tester.getRect(find.byType(UiKitExerciseCard).last);
    final buttons = find.byType(UiKitButton);
    final start = tester.getRect(buttons.first);
    final add = tester.getRect(buttons.last);
    expect(start.top - last.bottom, 32);
    expect(add.top - start.bottom, 12);
    expect(852 - add.bottom, 54);
  }, skip: !_enabled);
  testWidgets('overview_screen geometry at 393 × 1467', (tester) async {
    await _pumpScene(tester, const Size(393, 1467), _overview, images: _overviewImages, hero: true);
    expect(tester.getRect(find.byTooltip('Back')), const Rect.fromLTWH(16, 56, 44, 44));
    expect(tester.getTopLeft(find.text('TUE · WEEK 1 · ADAPTATION')), const Offset(16, 166));
    expect(tester.getTopLeft(find.text('LEGS & GLUTES')), const Offset(16, 193));
    expect(
      tester.getTopLeft(find.text('Build lower-body strength and improve muscle tone with this 8-exercise routine.')),
      const Offset(16, 320),
    );
    expect(tester.getTopLeft(find.text('EXERCISES')), const Offset(16, 512));
    final cards = find.byType(UiKitExerciseCard);
    final groups = find.byType(UiKitOverviewSuperset);
    expect(tester.getRect(cards.at(0)), const Rect.fromLTWH(16, 593, 361, 74));
    expect(tester.getRect(groups.at(0)), const Rect.fromLTWH(16, 710, 361, 174));
    expect(tester.getRect(cards.at(1)), const Rect.fromLTWH(16, 892, 361, 74));
    expect(tester.getRect(groups.at(1)), const Rect.fromLTWH(16, 974, 361, 174));
    expect(tester.getRect(cards.at(2)), const Rect.fromLTWH(16, 1191, 361, 74));
    final buttons = find.byType(UiKitButton);
    expect(tester.getRect(buttons.first), const Rect.fromLTWH(16, 1297, 361, 52));
    expect(tester.getRect(buttons.last), const Rect.fromLTWH(16, 1361, 361, 52));
  }, skip: !_enabled);
  // Frame 518:5716 at 1×. Keep the backdrop inside the capture and omit OS chrome.
  const overviewRegions = {
    'overview_screen': Rect.fromLTWH(0, 44, 393, 1389),
    'overview_hero': Rect.fromLTWH(0, 44, 393, 264),
    'overview_chips': Rect.fromLTWH(16, 265, 361, 33),
    'overview_stages': Rect.fromLTWH(16, 376, 361, 108),
    'overview_exercise': Rect.fromLTWH(16, 593, 361, 74),
    'overview_superset': Rect.fromLTWH(16, 710, 361, 174),
    'overview_start': Rect.fromLTWH(0, 1293, 393, 64),
    'overview_add': Rect.fromLTWH(16, 1361, 361, 52),
  };
  for (final flat in [false, true]) {
    testWidgets('overview_screen_full${flat ? '_flat' : ''} (518:5716)', (tester) async {
      await _pumpScene(
        tester,
        const Size(393, 1467),
        () => WorkoutScreenChrome(child: _overview()),
        images: _overviewImages,
        hero: true,
      );
      if (flat) await flattenWorkoutCapture(tester);
      await expectUIKitGolden(
        find.byKey(_frame),
        flat ? 'overview_screen_full_flat' : 'overview_screen_full',
        folder: 'pages/WorkoutOverviewPage',
      );
    }, skip: !_enabled);
  }
  for (final entry in overviewRegions.entries) {
    testWidgets(entry.key, (tester) async {
      await _pumpScene(tester, const Size(393, 1467), _overview, images: _overviewImages, hero: true);
      await expectUIKitGolden(find.byKey(_frame), entry.key, region: entry.value);
    }, skip: !_enabled);
  }
  _golden(
    'overview_button',
    '489:2771',
    const Size(393, 104),
    () => Padding(
      padding: const EdgeInsets.only(left: 16, top: 24, right: 16),
      child: UiKitButton.glowing(label: 'Save changes', onPressed: () {}),
    ),
  );
  testWidgets('exercise sheet uses Figma typography and colors', (tester) async {
    await _pumpScene(tester, const Size(393, 433), _sheet, images: ['kickback']);
    void checkText(
      String label,
      String family,
      FontWeight weight,
      double size,
      double lineHeight,
      double tracking,
      Color color,
    ) {
      final finder = find.descendant(of: find.text(label), matching: find.byType(RichText));
      final style = tester.widget<RichText>(finder).text.style!;
      expect(
        [style.fontFamily, style.fontWeight, style.fontSize, style.height! * size, style.letterSpacing, style.color],
        [family, weight, size, lineHeight, tracking, color],
        reason: label,
      );
    }

    checkText('CABLE KICKBACK', FontFamily.firaSansExtraCondensed, FontWeight.w800, 32, 32, 0, Colors.white);
    checkText('SUPERSET 2 · 12 REPS / LEG', FontFamily.onest, FontWeight.w600, 12, 15, .72, const Color(0xFFC9A46A));
    checkText('Reorder exercises', FontFamily.onest, FontWeight.w600, 16, 20, 0, Colors.white);
    checkText('Replace exercise', FontFamily.onest, FontWeight.w600, 16, 20, 0, Colors.white);
    checkText('Delete exercise', FontFamily.onest, FontWeight.w600, 16, 20, 0, const Color(0xFFFF5C5E));
    for (final label in [
      'Choose an action for this exercise.',
      'Change the order or move within the superset',
      'Pick an alternative for the same muscles',
      'Remove from this workout',
    ]) {
      checkText(label, FontFamily.onest, FontWeight.w400, 12, 15, 0, const Color(0xFF9E978C));
    }
    expect(
      find.ancestor(
        of: find.byType(Image),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == Colors.white.withValues(alpha: .06),
        ),
      ),
      findsOneWidget,
    );
  }, skip: !_enabled);
  // Node 518:5780, 393 × 852 at 1×. Each crop includes the modal backdrop.
  const sheetRegions = {
    'exercise_sheet_modal_flat': Rect.fromLTWH(0, 0, 393, 852),
    'exercise_sheet_modal': Rect.fromLTWH(0, 0, 393, 852),
    'exercise_sheet': Rect.fromLTWH(0, 419, 393, 433),
    'sheet_exercise': Rect.fromLTWH(29, 501, 335, 70),
    'sheet_actions': Rect.fromLTWH(29, 591, 335, 220),
    'sheet_action': Rect.fromLTWH(30, 669, 333, 77),
  };
  for (final entry in sheetRegions.entries) {
    testWidgets(entry.key, (tester) async {
      await _pumpScene(
        tester,
        const Size(393, 852),
        () => Stack(
          children: [
            _overview(),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 44,
                child: Image(image: _image('sheet_backdrop'), fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ),
          ],
        ),
        images: [..._overviewImages, 'sheet_backdrop'],
        hero: true,
        systemBar: true,
      );
      final context = tester.element(find.byType(WorkoutOverviewLayout));
      final content = _sheetContent();
      showUiKitActionSheet(context: context, header: content.header, actions: content.actions);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(UiKitBottomSheetSurface)), const Rect.fromLTWH(8, 467, 377, 377));
      expect(tester.getRect(find.byType(UiKitSheetExerciseHeader)), const Rect.fromLTWH(29, 501, 335, 70));
      expect(
        tester.getRect(find.byType(UiKitSheetActions<WorkoutExerciseAction>)),
        const Rect.fromLTWH(29, 591, 335, 220),
      );
      final flat = entry.key == 'exercise_sheet_modal_flat';
      if (flat) await flattenWorkoutCapture(tester);
      await expectUIKitGolden(
        find.byKey(_frame),
        entry.key,
        region: entry.value,
        folder: flat ? 'pages/WorkoutOverviewPage' : null,
      );
    }, skip: !_enabled);
  }

  testWidgets('exercise sheet returns each action for the selected exercise', (tester) async {
    const exercise = WorkoutExercise(
      PlannedExercise(
        id: 'plan',
        exerciseId: 'kickback',
        position: 0,
        supersetId: 'b',
        sets: [
          PlannedSet(id: 'set', position: 0, kind: 'working', minReps: 12),
        ],
      ),
      Exercise(id: 'kickback', name: 'Cable kickback', measurementType: 'reps', categoryId: 1, muscles: []),
    );
    WorkoutExerciseAction? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => UiKitExerciseCard(
              row: UiKitOverviewExerciseRow(
                title: exercise.exercise.name,
                subtitle: '12 reps',
                onActions: () async {
                  selected = await showWorkoutExerciseActions(context: context, exercise: exercise, supersetNumber: 2);
                },
              ),
            ),
          ),
        ),
      ),
    );
    for (final action in WorkoutExerciseAction.values) {
      await tester.tap(find.byTooltip('Exercise actions'));
      await tester.pumpAndSettle();
      expect(find.text('SUPERSET 2 · 12 REPS'), findsOneWidget);
      final tile = find.byWidgetPredicate(
        (w) => w is UiKitSheetActionTile<WorkoutExerciseAction> && w.action.value == action,
      );
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(selected, action);
      expect(find.byType(UiKitSheetExerciseHeader), findsNothing);
    }
  });
}

const _overviewImages = ['cat_cow', 'deadlift', 'goblet', 'squat_hold', 'kickback', 'abductor', 'stretch'];

final _images = <String, MemoryImage>{};

MemoryImage _image(String name) => _images.putIfAbsent(
  name,
  () => MemoryImage(File('test/uikit/fixtures/$name.png').readAsBytesSync()),
);

UiKitOverviewExerciseRow _exercise(String title, String subtitle, String image, {String? badge}) =>
    UiKitOverviewExerciseRow(
      title: title,
      subtitle: subtitle,
      image: _image(image),
      badge: badge,
      onActions: () {},
    );

Widget _overview() => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: const EdgeInsets.only(top: 44, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
    ),
    child: WorkoutOverviewLayout(
      title: 'Legs & glutes',
      eyebrow: 'Tue · Week 1 · Adaptation',
      chips: const ['50 min', '8 exercises', 'With equipment'],
      description: 'Build lower-body strength and improve muscle tone with this 8-exercise routine.',
      onBack: () {},
      onRefresh: () async {},
      onAdd: () {},
      onStart: () {},
      startLabel: 'Start workout',
      stages: [
        OverviewStage(
          title: 'Warm-up',
          sectionTitle: 'Warm-up',
          summary: '2 min',
          exerciseCount: 1,
          cards: [UiKitExerciseCard(row: _exercise('Cat-cow', '1 min × 2 sets', 'cat_cow'))],
        ),
        OverviewStage(
          title: 'Main',
          sectionTitle: 'Main workout',
          summary: '42 min · 5 ex.',
          exerciseCount: 5,
          cards: [
            UiKitOverviewSuperset(
              label: 'Superset 1 · 3 rounds',
              rows: [
                _exercise('Romanian deadlift', '72 kg × 10 reps', 'deadlift', badge: 'A1'),
                _exercise('Goblet squat', '72 kg × 10 reps', 'goblet', badge: 'A2'),
              ],
            ),
            UiKitExerciseCard(row: _exercise('Squat hold', '15 reps', 'squat_hold')),
            UiKitOverviewSuperset(
              label: 'Superset 2 · 3 rounds',
              rows: [
                _exercise('Cable kickback', '12 reps / leg', 'kickback', badge: 'B1'),
                _exercise('Abductor machine', '72 kg × 10 reps', 'abductor', badge: 'B2'),
              ],
            ),
          ],
        ),
        OverviewStage(
          title: 'Cool down',
          sectionTitle: 'Cool down',
          summary: '6 min',
          exerciseCount: 1,
          cards: [UiKitExerciseCard(row: _exercise('Stretching', '6 min', 'stretch'))],
        ),
      ],
    ),
  ),
);

Widget _sheet() => Padding(
  padding: const EdgeInsets.only(top: 48),
  child: _sheetContent(),
);

UiKitActionSheet<WorkoutExerciseAction> _sheetContent() => UiKitActionSheet<WorkoutExerciseAction>(
  header: UiKitSheetExerciseHeader(
    title: 'Cable kickback',
    label: 'Superset 2 · 12 reps / leg',
    image: _image('kickback'),
  ),
  actions: workoutExerciseSheetActions,
  onSelected: (_) {},
);

void _golden(
  String name,
  String nodeId,
  Size size,
  Widget Function() scene, {
  List<String> images = const [],
  bool hero = false,
}) {
  testWidgets('$name ($nodeId)', (tester) async {
    await _pumpScene(tester, size, scene, images: images, hero: hero);
    await expectUIKitGolden(find.byKey(_frame), name);
  }, skip: !_enabled);
}

Future<void> _pumpScene(
  WidgetTester tester,
  Size size,
  Widget Function() scene, {
  List<String> images = const [],
  bool hero = false,
  bool systemBar = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(theme: fitTheme(), home: const SizedBox()));
  final context = tester.element(find.byType(SizedBox).last);
  await tester.runAsync(() async {
    await precacheImage(workoutStatusSymbols, context);
    if (hero) await precacheImage(Assets.workout.overviewFigma.provider(), context);
    for (final name in images) {
      await precacheImage(_image(name), context);
    }
  });
  final home = Scaffold(
    body: Align(alignment: Alignment.topLeft, child: scene()),
  );
  await tester.pumpWidget(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MaterialApp(
        theme: fitTheme(),
        debugShowCheckedModeBanner: false,
        builder: systemBar
            ? (_, child) => RepaintBoundary(
                key: _frame,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaQuery(
                      data: MediaQueryData.fromView(tester.view).copyWith(
                        padding: const EdgeInsets.only(top: 44, bottom: 34),
                        viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
                      ),
                      child: child!,
                    ),
                    Positioned(
                      left: 129.5,
                      bottom: 7,
                      width: 134,
                      height: 5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ],
                ),
              )
            : null,
        home: systemBar ? home : RepaintBoundary(key: _frame, child: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _WorkoutGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
