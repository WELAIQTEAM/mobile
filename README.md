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

Keep the PNGs together in `test/uikit/.goldens/`. For Today, save the 393 × 623
Figma export as `today_card_figma.png`. Capture writes `today_card_flutter.png`.
Comparison writes `today_card_comparison.png` with Figma on the left and
Flutter on the right, including when the images match.
On a pixel mismatch, comparison writes the Flutter image, `today_card_diff.png`,
and `today_card_diff_overlay.png` in the same directory and reports the mismatch
percentage. The glass panel pilot follows the same naming with `glass_panel`
and a 320 × 160 scene. Match the backdrop and crop when exporting a reference.

Git ignores `.goldens/`. Ordinary test runs skip these tests.

The host test verifies the Flutter test renderer. For GPU-dependent glass
effects, verify the target mobile renderer separately.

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
