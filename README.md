# fitai

## Use case failures

Each use case that can fail must have its own `<UseCase>Failure` type in a
separate file under the feature's `domain/model/failures/`. Do not reuse a
feature-wide failure type or another use case's failure for a new operation.
Expose that failure in the use case's `Either` result and keep the repository,
error mapping, and presentation state aligned with it. Preserve the underlying
cause and provide an appropriate user-facing error for the operation. Existing
shared failure types in older code are not a pattern for new use cases.

## Generated Dart files

Generated `.g.dart` files and FlutterGen assets in `lib/gen/` are not committed.
After installing dependencies, generate these files before running or building the app:

```sh
make generate
```

`make generate` runs `build_runner` for FlutterGen and Drift, then runs Pigeon
for the watch sync bindings. Pigeon is a separate generator and is not invoked
by `build_runner`.

## Local UIKit screenshot tests

Use the Flutter SDK pinned in `.fvmrc` through FVM. From the project root, capture
or compare the Today card with these commands.

```sh
make uikit-capture UIKIT_TEST=test/uikit/today_card_golden_test.dart
make uikit-compare UIKIT_TEST=test/uikit/today_card_golden_test.dart
```

Full screens live in `test/uikit/.goldens/pages/<PageClass>/`. Components live in
`test/uikit/.goldens/components/<WidgetClass>/`. The folder uses the exact Dart
class name, including capitalization. Each scenario keeps its own filename prefix.
Give every Figma state its own scenario, reference and comparison in the owning
widget folder. Include the Figma node ID in the state test and run all variants
together, e.g. `--plain-name "UiKitSetRow active_set_"` in the active workout suite.
Register each capture in `uiKitGoldenFolder` in `test/uikit/local_uikit_goldens.dart`.
For example, `test/uikit/.goldens/components/UiKitBottomNavigation/home_nav_figma.png` is compared
with the production navigation widget. A comparison writes
`home_nav_comparison.png` with Figma on the left. A mismatch also writes
`home_nav_flutter.png`, `home_nav_diff.png` and `home_nav_diff_overlay.png`.

Each comparison PNG includes a diagnostic footer. Its sibling `*_comparison.json`
contains the same measurements and up to three localized findings. The reporter
uses Python 3 with Pillow and NumPy. Regenerate saved reports with
`python3 tool/golden_report.py test/uikit/.goldens`.

- The primary Figma score, `visual_error_pct`, is the percentage of pixels where the maximum absolute premultiplied RGBA channel difference exceeds 2 on the 0–255 scale. The tolerance comes from the gradient and backdrop-blur controls. A Figma golden passes when the dimensions match and at most 10% of its pixels exceed the channel tolerance. The layer report highlights individual regions above the same limit. The flat Flutter regression capture is still compared pixel for pixel.
- `mismatch_pct` counts pixels with any differing premultiplied RGBA channel.
- `rgb_mae_0_255` measures the mean absolute RGB channel error and
  `rgba_delta_gt_16_pct` counts pixels with a channel deviation above 16.
- Regions are 96 × 32 px tiles, clipped at the image boundary, ranked by total
  absolute RGBA error. Coordinates are relative to the upper left of the capture.
  Evidence includes the fraction of error at edges (neighbour contrast ≥ 12),
  the gain after a local shift, or the spread of smooth colour residuals (P90−P10).
  Glyph-like edges, gradients and shadows are visual hypotheses. Font identity
  requires checking the Flutter style and Figma layer.
- On a size mismatch the report gives both dimensions and leaves the percentage
  null. Historical comparisons use their own composited panels.

The home test uses the 393 × 2106 export of Figma frame `518:5600` at 1×.
Remove rows 594–839 (the deferred Program section), then crop each reference
using the rectangles in `test/uikit/today_card_golden_test.dart`. They exclude
the OS status and home indicators and preserve each component’s backdrop.

Git ignores `.goldens/`. Ordinary test runs skip these tests.

The host test verifies the Flutter test renderer. For GPU-dependent glass
effects, verify the target mobile renderer separately.

Scroll profiling results, visual trade-offs, and upcoming experiments are tracked in the [rendering performance register](docs/performance/README.md).

## Launcher icons

The source images for the iOS, Android and Wear OS launcher icons are in
`assets/icon/`. To regenerate the platform icon resources after changing them,
install Pillow (`python3 -m pip install Pillow`) and run:

```sh
python3 tool/generate_app_icons.py
```

The generated platform resources are checked in; Pillow is not needed to build
the app. Android uses separate adaptive foreground and themed monochrome layers;
iOS includes the default, dark and tinted appearances.

## Android release APK

Run `make release` to generate the required Dart bindings and build a release APK
using the Flutter version from FVM. The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`. Release builds use the production
environment.

The current Android release configuration signs the APK with the debug key.

## Local development services

The backend API uses `http://localhost:8000/` on the host. The development Logto
application uses `http://127.0.0.1:3001/`, app ID
`stblbucq7qo4sbbjxtex7`, and redirect URI `com.fitai.fitai://callback`.
Its API resource is `https://api.fitness.local`, matching the backend's
`LOGTO_AUDIENCE`. Register that exact API resource in the local Logto console.
Logto settings for each environment are centralized in
`lib/core/data/api_endpoints.dart`. Debug and profile builds use the development
environment, while release builds use production. The development API URL uses
the Android emulator host address `10.0.2.2`; Logto uses the forwarded loopback address.
Production uses `https://api.mindoo.ru` and Logto at `https://auth.mindoo.ru`
with API resource `https://api.mindoo.ru`. API and Logto settings are defined per
environment in `ApiEndpoints`. Staging has no API or Logto values configured yet.

- For the iOS simulator, change the development API URL in `ApiEndpoints` to
  `localhost` and choose **Debug iOS Simulator (local services)**.
- Choose **Debug Android (local services)** for an Android emulator. Its launch
  task forwards emulator port 3001 to the host with `adb reverse`, so Logto is
  available at `http://127.0.0.1:3001/` inside the emulator.
  When launching from Android Studio or the terminal, run
  `bash .vscode/forward_local_ports.sh` before starting the app; VS Code's
  `preLaunchTask` does not run for those launch methods.

For a physical device, configure reachable API and HTTPS Logto URLs in
`ApiEndpoints.development`. Keep the redirect URI equal to the URI configured
for the Logto application.
Register the same URI as a post-sign-out redirect URI in the Logto application
for each environment; Android and web use it to finish the Logto sign-out flow.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
