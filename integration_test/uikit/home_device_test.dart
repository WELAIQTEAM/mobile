import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/home_design_scene.dart';
import '../../test/uikit/home_navigation_blur_test.dart' show checkHomeNavigationBlur;
import 'design_capture.dart';
import 'progress_scroll_profile.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Profile opening and scrolling Home with program phases', (tester) async {
    await profileProgressScroll(tester, binding, const HomeDesignScene());
  });
  testWidgets(
    'Capture an active workout on Home',
    (tester) => captureDesign(
      tester,
      binding,
      scene: const HomeDesignScene(active: true),
      size: homeDesignSize,
      scenario: 'home_active',
      images: [Assets.home.coach.provider()],
    ),
  );
  testWidgets('Live blur on a moving edge', checkHomeNavigationBlur);
  testWidgets(
    'Capture the home design on the device compositor',
    (tester) => captureDesign(
      tester,
      binding,
      scene: const HomeDesignScene(),
      size: homeDesignSize,
      scenario: 'home',
      images: [Assets.home.coach.provider()],
    ),
  );
}
