---
name: fitai-uikit-goldens
description: Implement or refine FitAI Flutter components from Figma and verify them with local UIKit golden tests. Use for pixel-perfect component work, visual comparisons, and diagnosing screenshot differences.
---

# FitAI UIKit golden tests

Read the repository `AGENTS.md` and `lib/uikit/AGENTS.md`. Use the production widget and theme in the test. For the test conventions, see `test/uikit/today_card_golden_test.dart` and `test/uikit/local_uikit_goldens.dart`.

## Prepare the reference

1. Read the exact Figma node and inspect its visible layers, component properties, fonts, fills and effects. Export a Figma PNG at 1×. For glass or shadows, use a frame or screenshot that includes the backdrop and enough surrounding space to capture shadows. Record the export dimensions and node ID.
2. Save full-screen references under `test/uikit/.goldens/pages/<PageClass>/` and component references under `test/uikit/.goldens/components/<WidgetClass>/`. Use the exact case-sensitive production Dart class name for the directory. For an inline region, use its owning widget. Store variants together with separate `<scenario>_figma.png` filenames. Keep PNGs local in the ignored `.goldens` directory. If the Figma export is unavailable, capture Flutter and record that visual comparison is pending until the reference is available.

## Components with multiple states

Enumerate every supplied Figma variant or state instance before editing. Register an individually named golden test for each state, with its Figma node ID, production widget state and its own reference in the shared component folder. For scene crops, assert the widget at the capture location actually has the expected state. Run the entire state matrix even when the first comparison fails. Report results and comparison paths for every state. Record missing references explicitly.

## Render and compare

1. Create or update `test/uikit/<scenario>_golden_test.dart`. Keep the test opt-in with `bool.fromEnvironment('UIKIT_GOLDENS')`. Mount the production widget with the same state, data, fonts and background as the reference. Fix the view dimensions and DPR to match the export and wrap the whole capture area in a `RepaintBoundary`. For shadows, use the binding in the Today card test as a model. For glass, include the backdrop inside the capture boundary.
2. Register the scenario and its owner directory in `uiKitGoldenFolder` in `test/uikit/local_uikit_goldens.dart`. Call `await expectUIKitGolden(finder, '<scenario>')`. Use the scenario name as the filename prefix. Pass the test path explicitly to run only the component with a local reference.

```sh
make uikit-capture UIKIT_TEST=test/uikit/today_card_golden_test.dart
make uikit-compare UIKIT_TEST=test/uikit/today_card_golden_test.dart
```

Capture writes `<scenario>_flutter.png`. Each comparison writes `<scenario>_comparison.png` with Figma on the left and Flutter on the right. On pixel mismatch, comparison also reports the exact differing pixel count and writes `<scenario>_flutter.png`, `<scenario>_diff.png`, and `<scenario>_diff_overlay.png`. Keep these files beside the reference. In reports use paths relative to `.goldens/`, for example `pages/ExerciseProgressPage/exercise_progress_comparison.png` and `components/ExerciseHistoryChart/exercise_progress_chart_comparison.png`.

Each comparison PNG includes a diagnostic footer. Keep its matching `<scenario>_comparison.json` beside it. For technical handoff cite the strict mismatch percentage, RGB MAE, the affected region (x, y, width, height), and its measured signal. Treat local shift, glyph-like contours and varying fills as hypotheses unless verified against a widget or Figma layer. Use `python3 tool/golden_report.py test/uikit/.goldens` to refresh reports from saved pairs.

## Refine the component

- For an existing widget, compare before editing so the effect of each change can be measured. First align the capture and fix missing fonts or assets. Then inspect geometry, typography, fill, borders and shadows as separate causes. Change a shared UIKit component when the requested style applies to its callers.
- Report the strict differing pixel count or percentage. For subtle color shifts, also report the mean absolute difference per RGB channel on the 0–255 scale or the share of pixels with a channel difference greater than an explicitly stated threshold. Keep the default comparison strict.
- Re-run the comparison after changing the widget. State whether it passed and describe the largest remaining differences. Distinguish the host test renderer from device rendering. Keep the latest standard output and retain the final images in the component directory. Allow up to three measured refinement passes per component, stopping early on an exact match.
