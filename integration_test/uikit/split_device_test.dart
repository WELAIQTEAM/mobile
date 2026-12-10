import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/reorder_drop_check.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Pull B2 out of the second superset, release and undo', (tester) async {
    final photos = deviceOverviewPhotos();
    late TestGesture drag;
    await captureDesign(
      tester,
      binding,
      scene: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => splitDesignScene(photos))),
      size: const Size(393, 1048),
      scenario: 'split',
      images: photos.values.toList(),
      prepare: (tester) async {
        drag = await pullSupersetRow(tester, 'B2');
      },
    );
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('Superset 2 split into 2 exercises'), findsOneWidget);
    final toast = tester.getRect(find.ancestor(of: find.text('Undo'), matching: find.byType(Material)).first);
    final dpr = tester.view.devicePixelRatio;
    binding.reportData!['undoRect'] = [
      toast.left,
      toast.top,
      toast.right,
      toast.bottom,
    ].map((v) => (v * dpr).round()).toList();
    await binding.takeScreenshot('undo');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('B2'), findsOneWidget);
  });
}
