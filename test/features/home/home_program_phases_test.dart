import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/home/home_program_phases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    List<int> weeks, {
    double width = 329,
    double inset = 0,
    int? current,
    String title = 'A',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: HomeProgramPhases(
              horizontalInset: inset,
              program: TrainingProgram(
                id: 'test',
                title: 'Program',
                status: 'active',
                startDate: DateTime(2026),
                durationWeeks: weeks.fold(0, (a, b) => a + b),
                currentPhase: current,
                phases: [for (final (i, count) in weeks.indexed) (title: i == 0 ? title : 'B$i', durationWeeks: count)],
                counts: (total: 0, finished: 0, skipped: 0),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<Finder> bars(WidgetTester tester) {
    final all = find.byType(Expanded);
    return [for (var i = 0; i < all.evaluate().length; i++) all.at(i)];
  }

  testWidgets('One phase fills the card and one week is a single full-width bar', (tester) async {
    await show(tester, [1]);
    expect(tester.getSize(bars(tester).single).width, 329);
    expect(find.byType(Scrollable), findsNothing);
  });
  testWidgets('Intrinsic week widths and gaps at each duration boundary', (tester) async {
    for (final (count, width, gap) in [
      (2, 96.0, 4.0),
      (3, 96.0, 4.0),
      (4, 96.0, 4.0),
      (8, 196.0, 4.0),
      (9, 200.0, 4.0),
      (16, 200.0, 4.0),
      (17, 200.0, 2.0),
      (25, 200.0, 2.0),
      (26, 200.0, 2.0),
      (120, 200.0, 200 / 240),
    ]) {
      await show(tester, [count, 4], width: 180);
      final segments = bars(tester);
      expect(segments.length, count + 4);
      final first = tester.getRect(segments.first);
      expect(first.width, closeTo((width - (count - 1) * gap) / count, .001));
      expect(tester.getRect(segments[1]).left - first.right, closeTo(gap, .001));
    }
  });
  testWidgets('Fitting phases share spare width without scrolling', (tester) async {
    await show(tester, [1, 1, 1]);
    final segments = bars(tester);
    for (final segment in segments) {
      expect(tester.getSize(segment).width, closeTo((329 - 16) / 3, .001));
    }
    expect(tester.getRect(segments.last).right, closeTo(329, .001));
    expect(find.byType(Scrollable), findsNothing);
  });
  testWidgets('A long name expands to its cap and truncates on one line', (tester) async {
    const title = 'An unusually long phase name spanning several words';
    await show(tester, [1, 1], width: 250, title: title);
    expect(tester.getSize(bars(tester).first).width, 200);
    final label = tester.widget<Text>(find.text(title.toUpperCase()));
    expect(label.maxLines, 1);
    expect(label.overflow, TextOverflow.ellipsis);
  });
  testWidgets('Overflow clips at the card edges and scrolls the end insets with the phases', (tester) async {
    await show(tester, [4, 8, 16, 4], inset: 17);
    final scroll = find.byType(Scrollable);
    final position = tester.state<ScrollableState>(scroll).position;
    expect(position.viewportDimension, 329);
    expect(tester.getRect(bars(tester).first).left, 17);
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(tester.getRect(bars(tester).last).right, 329 - 17);
    await show(tester, [4, 8, 16, 4], inset: 17, current: 3);
    expect(tester.getRect(bars(tester)[4 + 8 + 16 - 1]).right, closeTo(329, .001));
  });
  testWidgets('Overflow starts at zero or at the right edge of the current phase', (tester) async {
    await show(tester, [4, 8, 16, 4]);
    ScrollPosition position() => tester.state<ScrollableState>(find.byType(Scrollable)).position;
    expect(position().pixels, 0);
    expect(
      find.byWidgetPredicate((widget) => widget is Wrap && widget.alignment == WrapAlignment.center),
      findsOneWidget,
    );
    await show(tester, [4, 8, 16, 4], current: 2);
    expect(position().pixels, 0);
    await show(tester, [4, 8, 16, 4], current: 3);
    expect(position().pixels, closeTo(96 + 196 + 200 + 16 - 329, .001));
    expect(position().pixels, lessThan(position().maxScrollExtent));
    await tester.drag(find.byType(Scrollable), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(position().pixels, 0);
  });
}
