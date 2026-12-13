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

## Android E2E smoke

[Run a Gherkin scenario on Android](integration_test/smoke/README.md). The default run uses isolated responses. Production writes require an explicit flag.

## Local UIKit screenshot tests

Add scenarios as each new screen and its components are implemented. Use the
same scenario name for both checks. In the paths below, `<owner>` means
`components/<WidgetClass>` or `pages/<PageClass>`, using the production Dart
class name with its original capitalization.

| Check | Test location | Reference committed to Git | Output under `build/uikit-goldens/` |
| --- | --- | --- | --- |
| Flutter regression | `test/uikit/regression/<scenario>_golden_test.dart` | `test/uikit/regression/goldens/<owner>/<scenario>.png` | `regression/<owner>/<scenario>/` |
| Device against Figma | `integration_test/uikit/<scenario>_device_test.dart` | `test/uikit/figma/<owner>/<scenario>.png` and sibling `<scenario>.json` | `figma/<owner>/<scenario>/<platform>/<device>/` |

**Regression.** Render the production widget in a reproducible host environment
using the Flutter SDK in `.fvmrc`. Pin fonts, logical viewport, pixel ratio,
theme, text scale and scenario data. Compare pixels against the last reviewed
Flutter capture. On mismatch write `actual.png` and `diff.png` to the output
directory. Review the visual change before updating the regression reference.

**Device against Figma.** Export each design state from its exact Figma node.
Record the node URL, logical dimensions and export scale in the sibling JSON.
Capture the running application on Android, then add iOS coverage as its scenarios
become available. Match state, theme, text scale, backdrop and crop. Export the
Figma frame at the native capture width divided by the logical frame width.
Keep both PNGs at their original resolution. After cropping the same region,
verify that both width and height match in physical pixels before computing the
diff. If either dimension differs, check the export scale and crop bounds.
Save `actual.png`, `comparison.png`, `diff.png` and
`report.json` in the device output directory. Include the device, OS version,
pixel ratio, text scale and comparison measurements in the report. Refresh the
Figma reference only from a reviewed design export.

Scroll profiling results, visual trade-offs, and upcoming experiments are tracked in the [rendering performance register](docs/performance/README.md).

In the workout preview, Replace and Reorder apply to the next start only. Start persists the request body and its idempotency key before sending. A timeout or an app restart replays that request for the same account. If the server rejects the row IDs, order, superset grouping, or replacement targets (422), the app refreshes the preview data and asks the user to review the plan. A key conflict (409) prompts the user to reopen the preview.

Run the workout template lifecycle on Android with `tool/run_workout_template_check.sh <serial>`.
The runner checks the test APK's application ID and exercises preview, editing, start, completion and resume using isolated HTTP responses.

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
