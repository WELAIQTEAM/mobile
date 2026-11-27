import 'package:fitai/gen/fonts.gen.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../scenes/set_states_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Set logging variants with the active weight field focused', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('set_states_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = setStatesSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await (FontLoader(FontFamily.onest)..addFont(rootBundle.load('assets/fonts/Onest.ttf'))).load();
    await tester.pumpWidget(const MaterialApp(home: RepaintBoundary(child: SetStatesScene())));
    await tester.pumpAndSettle();
    await focusActiveSet(tester);
    final root = find.byWidgetPredicate((widget) => widget is RepaintBoundary && widget.child is SetStatesScene);
    await expectLater(root, matchesGoldenFile('goldens/components/UiKitSetRow/set_states.png'));
    final active = find.byKey(const ValueKey('Active'));
    final inputs = find.descendant(of: active, matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(inputs.first).focusNode.hasFocus, isTrue);
    await tester.tap(inputs.last);
    await tester.pump();
    expect(tester.widget<EditableText>(inputs.last).focusNode.hasFocus, isTrue);
    final locked = find.byKey(const ValueKey('Locked'));
    expect(find.descendant(of: locked, matching: find.byType(EditableText)), findsNothing);
    expect(find.descendant(of: locked, matching: find.text('—')), findsNWidgets(2));
    expect(tester.widget<InkWell>(find.descendant(of: locked, matching: find.byType(InkWell))).onTap, isNull);
  });

  testWidgets('In-flight logging prevents a duplicate submission', (tester) async {
    var submissions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: UiKitSetRow(
            number: 1,
            weight: 72,
            repetitions: 10,
            target: '72 kg × 10',
            listStyle: true,
            isActive: true,
            isLogging: true,
            onWeightChanged: (_) {},
            onRepetitionsChanged: (_) {},
            onComplete: () => submissions++,
          ),
        ),
      ),
    );
    final saving = find.byType(CupertinoActivityIndicator);
    expect(saving, findsOneWidget);
    await tester.tap(saving);
    expect(submissions, 0);
  });
}
