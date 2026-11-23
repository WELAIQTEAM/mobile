import 'dart:convert';
import 'dart:io';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/uikit.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frame = Key('active-workout-golden');

void main() {
  if (_enabled) _ActiveWorkoutGoldenBinding();

  for (final listStyle in [false, true]) {
    testWidgets('Set saving stays centered in the ${listStyle ? 'list' : 'compact'} action', (tester) async {
      var recorded = 0;
      Future<void> pumpRow({required bool isLogging}) => tester.pumpWidget(
        MaterialApp(
          theme: fitTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 327,
              child: UiKitSetRow(
                number: 1,
                target: '15 reps',
                repetitions: 15,
                weight: 0,
                isActive: true,
                isCurrent: true,
                listStyle: listStyle,
                isLogging: isLogging,
                onRepetitionsChanged: (_) {},
                onWeightChanged: (_) {},
                onComplete: () => recorded++,
              ),
            ),
          ),
        ),
      );

      await pumpRow(isLogging: false);
      final action = find.byType(InkWell).last;
      final bounds = tester.getRect(action);
      await tester.tap(action);
      expect(recorded, 1);

      await pumpRow(isLogging: true);
      expect(tester.getRect(action), bounds);
      final spinner = find.descendant(of: action, matching: find.byType(CupertinoActivityIndicator));
      expect(tester.getCenter(spinner), bounds.center);
      await tester.tap(action);
      expect(recorded, 1);

      await pumpRow(isLogging: false);
      expect(spinner, findsNothing);
      await tester.tap(action);
      expect(recorded, 2);
    });
  }

  setUpAll(() async {
    if (!_enabled) return;
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      if (!const {'Sora', 'BarlowCondensed', 'Manrope', 'MaterialIcons'}.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false, warmUpMode: GlassWarmUpMode.never);
  });

  _golden(
    'active_button',
    '483:2220',
    const Size(361, 52),
    UiKitButton.glass(
      label: 'Add exercise',
      leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
      onPressed: () {},
    ),
  );
  _golden(
    'active_progress',
    '495:2865',
    const Size(361, 79),
    const UiKitWorkoutProgress(
      title: 'Legs & glutes · Week 1',
      elapsed: '18:24',
      completedSets: 5,
      totalSets: 17,
    ),
  );
  final thumbnail = MemoryImage(File('test/uikit/fixtures/cat_cow.png').readAsBytesSync());
  _golden(
    'active_exercise',
    '495:2887',
    const Size(361, 203),
    UiKitActiveExerciseCard(
      title: 'Cat-cow',
      image: thumbnail,
      onTap: () {},
      onActions: () {},
      log: UiKitSetLog(
        listStyle: true,
        showRest: true,
        restEnabled: false,
        restLabel: 'Rest off',
        firstColumnLabel: 'SEC',
        rows: const [
          UiKitSetRow.completed(listStyle: true, number: 1, target: '45 sec × 5', firstValue: '45', secondValue: '5'),
        ],
        onRest: () {},
        onAddSet: () {},
      ),
    ),
    image: thumbnail,
  );

  _golden(
    'active_set_completed',
    '495:2907',
    const Size(327, 44),
    const UiKitSetRow.completed(
      listStyle: true,
      number: 1,
      target: '45 sec × 5',
      firstValue: '45',
      secondValue: '5',
    ),
    background: const Color(0xFF171A1D),
  );
  _golden(
    'active_set_skipped',
    '495:2948',
    const Size(327, 44),
    const UiKitSetRow.skipped(
      listStyle: true,
      number: 3,
      target: '72 kg × 10',
      firstValue: '72',
      secondValue: '10',
    ),
    background: const Color(0xFF171A1D),
  );
  _golden(
    'active_set_current',
    '495:3014',
    const Size(327, 44),
    _pending(1, current: true),
    background: const Color(0xFF171A1D),
  );
  _golden(
    'active_set_waiting',
    '495:3015',
    const Size(327, 44),
    _pending(2, current: false),
    background: const Color(0xFF171A1D),
  );
}

Widget _pending(int number, {required bool current}) => UiKitSetRow(
  listStyle: true,
  number: number,
  target: '15 reps',
  weight: 0,
  repetitions: 15,
  isActive: current,
  isCurrent: current,
  onRepetitionsChanged: (_) {},
  onWeightChanged: (_) {},
  onComplete: () {},
);

void _golden(String name, String id, Size size, Widget scene, {Color? background, ImageProvider? image}) {
  testWidgets('$name ($id)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (image != null) {
      const preload = Key('preload');
      await tester.pumpWidget(const MaterialApp(home: SizedBox(key: preload)));
      final context = tester.element(find.byKey(preload));
      await tester.runAsync(() => precacheImage(image, context));
    }
    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _frame,
            child: Scaffold(
              backgroundColor: background,
              body: Align(alignment: Alignment.topLeft, child: scene),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectUIKitGolden(find.byKey(_frame), name);
  }, skip: !_enabled);
}

class _ActiveWorkoutGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
