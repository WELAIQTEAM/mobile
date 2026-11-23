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

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frame = Key('frame');

void main() {
  if (_enabled) _WorkoutGoldenBinding();

  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      if (!const {'BarlowCondensed', 'Sora', 'Manrope', 'MaterialIcons'}.contains(family)) continue;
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
  testWidgets('overview_screen geometry at 393 × 1471', (tester) async {
    await _pumpScene(tester, const Size(393, 1471), _overview, images: _overviewImages, hero: true);
    expect(tester.getRect(find.byTooltip('Back')), const Rect.fromLTWH(16, 54, 44, 44));
    expect(tester.getTopLeft(find.text('TUE · WEEK 1 · ADAPTATION')), const Offset(16, 162));
    expect(tester.getTopLeft(find.text('LEGS & GLUTES')), const Offset(16, 189));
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
    expect(tester.getRect(buttons.first), const Rect.fromLTWH(16, 1297, 361, 56));
    expect(tester.getRect(buttons.last), const Rect.fromLTWH(16, 1365, 361, 52));
  }, skip: !_enabled);
  _golden(
    'overview_screen',
    '628:15888',
    const Size(393, 1471),
    _overview,
    images: _overviewImages,
    hero: true,
  );
  _golden(
    'overview_exercise',
    '628:15915',
    const Size(361, 74),
    () => UiKitExerciseCard(row: _exercise('Cat-cow', '1 min × 2 sets', 'cat_cow')),
    images: ['cat_cow'],
  );
  _golden(
    'overview_superset',
    '628:15919',
    const Size(361, 174),
    () => UiKitOverviewSuperset(
      label: 'Superset 1 · 3 rounds',
      rows: [
        _exercise('Romanian deadlift', '72 kg × 10 reps', 'deadlift', badge: 'A1'),
        _exercise('Goblet squat', '72 kg × 10 reps', 'goblet', badge: 'A2'),
      ],
    ),
    images: ['deadlift', 'goblet'],
  );
  _golden(
    'overview_start',
    '628:15943',
    const Size(393, 84),
    () => Padding(
      padding: const EdgeInsets.only(top: 4, left: 16, right: 16),
      child: UiKitButton.glowing(
        label: 'Start workout',
        leading: Assets.uikit.playTriangle.svg(width: 16, height: 16),
        onPressed: () {},
      ),
    ),
  );
  _golden(
    'overview_add',
    '628:15947',
    const Size(361, 52),
    () => UiKitButton.glass(
      label: 'Add exercise',
      leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
      onPressed: () {},
    ),
  );
  _golden(
    'overview_chips',
    '479:1964',
    const Size(69, 31),
    () => const UiKitChip(label: '50 min', variant: UiKitChipVariant.glass),
  );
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

    checkText('CABLE KICKBACK', 'BarlowCondensed', FontWeight.w800, 32, 32, .32, Colors.white);
    checkText('SUPERSET 2 · 12 REPS / LEG', 'Sora', FontWeight.w600, 12, 15, .72, const Color(0xFFC9A46A));
    checkText('Reorder exercises', 'Sora', FontWeight.w600, 16, 20, 0, Colors.white);
    checkText('Replace exercise', 'Sora', FontWeight.w600, 16, 20, 0, Colors.white);
    checkText('Delete exercise', 'Sora', FontWeight.w600, 16, 20, 0, const Color(0xFFFF5C5E));
    for (final label in [
      'Choose an action for this exercise.',
      'Change the order or move within the superset',
      'Pick an alternative for the same muscles',
      'Remove from this workout',
    ]) {
      checkText(label, 'Sora', FontWeight.w400, 12, 15, 0, const Color(0xFF9E978C));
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
  testWidgets('exercise_sheet_modal (628:15953)', (tester) async {
    // Figma's overview layers, exported before applying the dim overlay or sheet.
    await _pumpScene(
      tester,
      const Size(393, 852),
      () => Image(image: _image('sheet_backdrop')),
      images: ['sheet_backdrop', 'kickback'],
      systemBar: true,
    );
    final context = tester.element(find.byType(Scaffold));
    final content = _sheetContent();
    showUiKitActionSheet<int>(context: context, header: content.header, actions: content.actions);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(UiKitBottomSheetSurface)), const Rect.fromLTWH(8, 467, 377, 377));
    expect(tester.getRect(find.byType(UiKitSheetExerciseHeader)), const Rect.fromLTWH(29, 501, 335, 70));
    expect(tester.getRect(find.byType(UiKitSheetActions<int>)), const Rect.fromLTWH(29, 591, 335, 220));
    await expectUIKitGolden(find.byKey(_frame), 'exercise_sheet_modal');
  }, skip: !_enabled);
  _golden('exercise_sheet', '628:16015', const Size(393, 433), _sheet, images: ['kickback']);
  _golden(
    'sheet_exercise',
    '628:16018',
    const Size(335, 70),
    () => _sheetCrop(const Offset(29, 82)),
    images: ['kickback'],
  );
  _golden(
    'sheet_actions',
    '628:16027',
    const Size(335, 220),
    () => _sheetCrop(const Offset(29, 172)),
    images: ['kickback'],
  );
  _golden(
    'sheet_action',
    '628:16037',
    const Size(333, 77),
    () => _sheetCrop(const Offset(30, 250)),
    images: ['kickback'],
  );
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
          exerciseProgress: const [0],
          cards: [UiKitExerciseCard(row: _exercise('Cat-cow', '1 min × 2 sets', 'cat_cow'))],
        ),
        OverviewStage(
          title: 'Main',
          sectionTitle: 'Main workout',
          summary: '42 min · 5 ex.',
          exerciseProgress: const [0, 0, 0, 0, 0],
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
          exerciseProgress: const [0],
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

UiKitActionSheet<int> _sheetContent() => UiKitActionSheet<int>(
  header: UiKitSheetExerciseHeader(
    title: 'Cable kickback',
    label: 'Superset 2 · 12 reps / leg',
    image: _image('kickback'),
  ),
  actions: [
    UiKitSheetAction(
      value: 1,
      label: 'Reorder exercises',
      description: 'Change the order or move within the superset',
      iconAsset: Assets.uikit.iconActionReorder.path,
    ),
    UiKitSheetAction(
      value: 2,
      label: 'Replace exercise',
      description: 'Pick an alternative for the same muscles',
      iconAsset: Assets.uikit.iconActionReplace.path,
    ),
    UiKitSheetAction(
      value: 3,
      label: 'Delete exercise',
      description: 'Remove from this workout',
      iconAsset: Assets.uikit.iconActionDelete.path,
      destructive: true,
    ),
  ],
  onSelected: (_) {},
);

Widget _sheetCrop(Offset offset) => OverflowBox(
  alignment: Alignment.topLeft,
  minWidth: 393,
  maxWidth: 393,
  minHeight: 433,
  maxHeight: 433,
  child: Transform.translate(
    offset: -offset,
    child: Align(alignment: Alignment.topLeft, child: _sheet()),
  ),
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
