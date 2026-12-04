import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/uikit/components/chart/ui_kit_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/bar_chart_scene.dart';
import 'design_capture.dart';
import 'progress_scroll_profile.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('First layout and warm horizontal history scrolling', (tester) async {
    await profileProgressScroll(tester, binding, barChartPreview());
    binding.reportData!['refreshRate'] = tester.view.display.refreshRate;
  });
  final frames = <String, Object?>{};
  for (final name in ['week', 'week_selected', 'history']) {
    testWidgets('Capture chart $name', (tester) async {
      await captureDesign(
        tester,
        binding,
        scene: name == 'history' ? barChartHistoryScene() : barChartWeekScene(),
        size: const Size(361, 400),
        scenario: name,
        images: const [],
        prepare: (tester) async {
          if (name == 'week_selected') {
            final card = find.byType(WeekCard);
            final initialRect = tester.getRect(card);
            await tester.tap(find.text('9\nMon'));
            await tester.pumpAndSettle();
            expect(find.text('Core · 1,800 kg'), findsOneWidget);
            expect(tester.getRect(card), initialRect);
          }
        },
      );
      final data = binding.reportData!;
      frames[name] = {
        for (final field in [
          'offsets',
          'dpr',
          'physicalWidth',
          'textScale',
          'os',
          'buildMode',
          'firstSceneReadyUs',
          'firstSceneFrameUs',
          'scrollFrameUs',
          'refreshRate',
        ])
          field: data[field],
        'cardHeight': tester.getSize(find.byType(WeekCard)).height,
      };
      data['frames'] = frames;
    });
  }
}
