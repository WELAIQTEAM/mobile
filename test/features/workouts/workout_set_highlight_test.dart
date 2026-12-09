import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Highlight slides between sets and fades in place between exercise logs', (tester) async {
    Widget log(String exercise, int? row) => UiKitSetLog(
      key: ValueKey(exercise),
      currentRow: row,
      rows: const [SizedBox(height: 44, width: 200), SizedBox(height: 56, width: 200)],
      onAddSet: null,
    );
    Future<void> show(int? a, int? b) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Column(children: [log('a', a), log('b', b)])),
      ),
    );
    (double, double)? highlight(String exercise) {
      final finder = find.descendant(
        of: find.byKey(ValueKey(exercise)),
        matching: find.byWidgetPredicate((w) => w is CustomPaint && w.child is Column && w.painter != null),
      );
      final canvas = TestRecordingCanvas();
      tester.widget<CustomPaint>(finder).painter!.paint(canvas, tester.getSize(finder));
      if (canvas.invocations.isEmpty) return null;
      final args = canvas.invocations.single.invocation.positionalArguments;
      return ((args.first as RRect).top, (args.last as Paint).color.a);
    }

    await show(0, null);
    await tester.pumpAndSettle();
    final fullAlpha = highlight('a')!.$2;
    await show(1, null);
    await tester.pump(const Duration(milliseconds: 110));
    expect(highlight('a')!.$1, inExclusiveRange(0, 48));
    expect(highlight('a')!.$2, fullAlpha);
    await tester.pumpAndSettle();
    expect(highlight('a')!.$1, 48);

    await show(null, 0);
    await tester.pump(const Duration(milliseconds: 110));
    expect(highlight('a')!.$1, 48);
    expect(highlight('b')!.$1, 0);
    for (final id in ['a', 'b']) {
      expect(highlight(id)!.$2, inExclusiveRange(0, fullAlpha));
    }
    await tester.pumpAndSettle();
    expect(highlight('a'), isNull);
    expect(highlight('b'), (0.0, fullAlpha));
  });
}
