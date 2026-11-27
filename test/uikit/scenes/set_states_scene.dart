import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const setStatesSize = Size(391, 364);

class SetStatesScene extends StatelessWidget {
  const SetStatesScene({super.key});

  @override
  Widget build(BuildContext context) {
    const target = '72 kg × 10';
    Widget pending(String name, {bool locked = false}) => UiKitSetRow(
      key: ValueKey(name),
      listStyle: true,
      number: 1,
      weight: 72,
      repetitions: 10,
      target: target,
      isActive: !locked,
      onComplete: locked ? null : () {},
      onWeightChanged: (_) {},
      onRepetitionsChanged: (_) {},
    );
    return Material(
      color: UiKitTheme.of(context).colors.bgMain,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            pending('Pending'),
            pending('Active'),
            const UiKitSetRow.completed(
              listStyle: true,
              number: 1,
              target: target,
              firstValue: '72',
              secondValue: '10',
            ),
            const UiKitSetRow.skipped(listStyle: true, number: 1, target: target, firstValue: '72', secondValue: '10'),
            pending('Locked', locked: true),
          ],
        ),
      ),
    );
  }
}

Future<void> focusActiveSet(WidgetTester tester) async {
  final input = find.descendant(of: find.byKey(const ValueKey('Active')), matching: find.byType(EditableText)).first;
  tester.widget<EditableText>(input).focusNode.requestFocus();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
