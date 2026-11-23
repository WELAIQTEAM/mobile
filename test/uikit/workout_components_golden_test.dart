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
  }, skip: !_enabled);

  _golden(
    'up_next',
    '477:2187',
    const Size(361, 87),
    () => UiKitWorkoutCard(
      day: 'Thu',
      title: 'Upper body push',
      summary: '45 min · 7 exercises',
      onTap: () {},
    ),
  );
  _golden(
    'overview_exercise',
    '479:2042',
    const Size(361, 78),
    () => UiKitExerciseCard(
      row: _exercise('Squat hold', '15 reps', 'squat_hold'),
    ),
    images: ['squat_hold'],
  );
  _golden(
    'overview_superset',
    '479:2061',
    const Size(361, 181),
    () => UiKitOverviewSuperset(
      label: 'Superset 2 · 3 rounds',
      rows: [
        _exercise('Cable kickback', '12 reps / leg', 'kickback'),
        _exercise('Abductor machine', '72 kg × 10 reps', 'abductor'),
      ],
    ),
    images: ['kickback', 'abductor'],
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
  _golden('exercise_sheet', '487:2676', const Size(393, 469), _sheet, images: ['kickback']);
  _golden(
    'sheet_exercise',
    '487:2679',
    const Size(335, 68),
    () => _sheetCrop(const Offset(29, 84)),
    images: ['kickback'],
  );
  _golden(
    'sheet_actions',
    '487:2688',
    const Size(335, 230),
    () => _sheetCrop(const Offset(29, 172)),
    images: ['kickback'],
  );
  _golden(
    'sheet_action',
    '487:2698',
    const Size(333, 80),
    () => _sheetCrop(const Offset(30, 253)),
    images: ['kickback'],
  );
}

final _images = <String, MemoryImage>{};

MemoryImage _image(String name) => _images.putIfAbsent(
  name,
  () => MemoryImage(File('test/uikit/fixtures/$name.png').readAsBytesSync()),
);

UiKitOverviewExerciseRow _exercise(String title, String subtitle, String image) => UiKitOverviewExerciseRow(
  title: title,
  subtitle: subtitle,
  image: _image(image),
  badge: 'A1',
  onActions: () {},
);

Widget _sheet() => Padding(
  padding: const EdgeInsets.only(top: 48),
  child: UiKitActionSheet<int>(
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
  ),
);

Widget _sheetCrop(Offset offset) => OverflowBox(
  alignment: Alignment.topLeft,
  minWidth: 393,
  maxWidth: 393,
  minHeight: 469,
  maxHeight: 469,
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
}) {
  testWidgets('$name ($nodeId)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme: fitTheme(), home: const SizedBox()));
    final context = tester.element(find.byType(SizedBox).last);
    await tester.runAsync(() async {
      for (final name in images) {
        await precacheImage(_image(name), context);
      }
    });
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _frame,
            child: Scaffold(
              body: Align(alignment: Alignment.topLeft, child: scene()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectUIKitGolden(find.byKey(_frame), name);
  }, skip: !_enabled);
}

class _WorkoutGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
