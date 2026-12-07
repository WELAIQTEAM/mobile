import 'dart:async';

import 'package:fitai/uikit/components/chart/ui_kit_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

UiKitBarPoint point(int day) => UiKitBarPoint(
  label: '$day\nOct',
  date: 'Oct $day',
  value: day.toDouble(),
  valueLabel: '$day kg',
);

Widget scene(UiKitBarChart chart) => MaterialApp(
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: 327, child: chart),
    ),
  ),
);

void main() {
  testWidgets('Two points occupy the first two weekly slots and show the trend note', (tester) async {
    await tester.pumpWidget(scene(UiKitBarChart(points: [point(1), point(2)])));
    expect(find.text('Trend appears after 3 sessions.'), findsOneWidget);
    final left = tester.getTopLeft(find.byType(UiKitBarChart)).dx;
    expect(tester.getCenter(find.text('1\nOct')).dx, closeTo(left + 327 / 14, .1));
    await tester.tap(find.text('2\nOct'));
    await tester.pump();
    expect(find.text('OCT 2 · LAST'), findsOneWidget);
    await tester.tapAt(const Offset(10, 400));
    await tester.pump();
    expect(find.text('OCT 2 · LAST'), findsNothing);
  });

  testWidgets('Exercise sessions span the plot and select the tapped workout', (tester) async {
    await tester.pumpWidget(scene(UiKitBarChart(sessionLayout: true, points: [for (var i = 1; i <= 5; i++) point(i)])));
    final plot = tester.getRect(find.byType(ListView));
    expect(tester.getCenter(find.text('1\nOct')).dx, inInclusiveRange(plot.left + 16, plot.left + 20));
    expect(tester.getCenter(find.text('5\nOct')).dx, inInclusiveRange(plot.right - 20, plot.right - 16));
    await tester.tap(find.text('3\nOct'));
    await tester.pump();
    expect(find.text('OCT 3'), findsOneWidget);
  });

  testWidgets('Selection and dismissal preserve the size and position of a segmented chart', (tester) async {
    await tester.pumpWidget(
      scene(
        UiKitBarChart(
          points: [
            const UiKitBarPoint(
              label: '9\nMon',
              date: 'Mon, Dec 9',
              value: 4200,
              valueLabel: '4,200 kg',
              segments: [(value: 2400, label: 'Legs · 2,400 kg'), (value: 1800, label: 'Core · 1,800 kg')],
            ),
            point(10),
          ],
        ),
      ),
    );
    final bars = find.byType(ListView);
    final initialPlot = tester.getRect(bars);
    final chartContent = find.descendant(of: find.byType(UiKitBarChart), matching: find.byType(TapRegion)).first;
    final initialPanel = tester.getRect(chartContent);
    void expectStableLayout() {
      expect(tester.getRect(bars), initialPlot);
      expect(tester.getRect(chartContent), initialPanel);
    }

    await tester.tap(find.text('9\nMon'));
    await tester.pump();
    expect(find.text('MON, DEC 9 · 2 WORKOUTS'), findsOneWidget);
    expect(find.text('Core · 1,800 kg'), findsOneWidget);
    expectStableLayout();
    await tester.tap(find.text('10\nOct'));
    await tester.pump();
    expect(find.text('OCT 10 · LAST'), findsOneWidget);
    expectStableLayout();
    await tester.tapAt(const Offset(10, 400));
    await tester.pump();
    expect(find.text('OCT 10 · LAST'), findsNothing);
    expectStableLayout();
  });

  testWidgets('Long workout breakdowns scroll inside the hint', (tester) async {
    await tester.pumpWidget(
      scene(
        UiKitBarChart(
          points: [
            UiKitBarPoint(
              label: '9\nMon',
              date: 'Mon, Dec 9',
              value: 5,
              valueLabel: '5 sets',
              segments: [for (var i = 1; i <= 5; i++) (value: 1.0, label: 'Workout $i · 1 set')],
            ),
          ],
        ),
      ),
    );
    final plot = tester.getRect(find.byType(ListView));
    await tester.tap(find.text('9\nMon'));
    await tester.pump();
    final hint = find.byType(SingleChildScrollView);
    final scroll = tester.state<ScrollableState>(find.descendant(of: hint, matching: find.byType(Scrollable))).position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    await tester.drag(hint, const Offset(0, -140));
    await tester.pumpAndSettle();
    expect(scroll.extentAfter, 0);
    expect(find.text('Workout 5 · 1 set').hitTestable(), findsOneWidget);
    expect(tester.getRect(find.byType(ListView)), plot);
  });

  testWidgets('Column widths and scrolling at the grid boundaries', (tester) async {
    for (final count in [1, 5, 7, 8, 12, 13, 20]) {
      await tester.pumpWidget(
        scene(UiKitBarChart(key: ValueKey(count), points: [for (var i = 1; i <= count; i++) point(i)])),
      );
      final position = tester.state<ScrollableState>(find.byType(Scrollable)).position;
      final columns = count.clamp(7, 12);
      expect(position.maxScrollExtent, closeTo(count > 12 ? (count - 12) * 327 / 12 : 0, .01));
      expect(position.pixels, 0);
      final right = tester.getTopRight(find.byType(UiKitBarChart)).dx;
      final empty = (7 - count).clamp(0, 7);
      expect(tester.getCenter(find.text('$count\nOct')).dx, closeTo(right - (empty + .5) * 327 / columns, .01));
      expect(
        find.byWidgetPredicate((w) => w is SizedBox && w.width == 32 - (columns - 7) * 3.2 && w.height == 96),
        findsOneWidget,
      );
    }
  });

  testWidgets('Older history can be requested from a full first page of twelve', (tester) async {
    var loads = 0;
    final pending = Completer<void>();
    await tester.pumpWidget(
      scene(
        UiKitBarChart(
          points: [for (var i = 1; i <= 12; i++) point(i)],
          paginationEnabled: true,
          onLoadOlder: () {
            loads++;
            return pending.future;
          },
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(loads, 1);
    pending.complete();
  });

  for (final enabled in [false, true]) {
    testWidgets('History stays anchored on prepend with paginationEnabled=$enabled', (tester) async {
      final pending = Completer<void>();
      var loads = 0;
      Widget history(int first) => scene(
        UiKitBarChart(
          points: [for (var day = first; day <= 24; day++) point(day)],
          paginationEnabled: enabled,
          historyMaximum: 24,
          totalCount: 24,
          onLoadOlder: () {
            loads++;
            return pending.future;
          },
        ),
      );
      await tester.pumpWidget(history(5));
      await tester.tap(find.text('24\nOct'));
      await tester.pump();
      expect(find.text('OCT 24 · LAST'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('OCT 24 · LAST'), findsNothing);
      expect(loads, enabled ? 1 : 0);
      final fade = find.byWidgetPredicate(
        (w) =>
            w is IgnorePointer &&
            w.child is DecoratedBox &&
            ((w.child as DecoratedBox).decoration as BoxDecoration).gradient != null,
      );
      expect(fade, findsNothing);
      final anchor = tester.getCenter(find.text('8\nOct'));
      await tester.pumpWidget(history(1));
      expect(tester.getCenter(find.text('8\nOct')), anchor);
      expect(fade, findsOneWidget);
      pending.complete();
      await tester.pump();
    });
  }
}
