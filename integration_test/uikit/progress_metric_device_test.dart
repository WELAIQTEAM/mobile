import 'progress_scroll_profile.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/progress_design_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final measure = ProgressMeasure.values.singleWhere(
    (m) => m.slug == const String.fromEnvironment('metric', defaultValue: 'sets'),
  );

  if (!const bool.fromEnvironment('visualOnly')) {
    testWidgets(
      'Profile first layout and warm scrolling',
      (tester) => profileProgressScroll(tester, binding, detailDesignScene(measure)),
    );
  }
  testWidgets('Capture progress ${measure.slug}', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: detailDesignScene(measure),
      size: detailSceneSize(measure),
      scenario: measure.slug,
      images: const [],
    );
  });
}
