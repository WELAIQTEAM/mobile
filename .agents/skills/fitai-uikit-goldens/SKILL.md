---
name: fitai-uikit-goldens
description: Implement FitAI widgets from Figma and verify host regression captures and mobile device conformance as each screen is introduced.
---

# FitAI UIKit golden tests

Read the repository AGENTS.md, lib/uikit/AGENTS.md and the “Local UIKit screenshot tests” section in README.md for reference, test and output paths. Work one screen at a time. Enumerate the supplied Figma states and capture the production widget with the corresponding data, fonts, theme and backdrop.

Follow the screen development cycle in the repository AGENTS.md. After accepting the Figma implementation, convert shipped raster assets to WebP, simplify the components, scope state updates, and profile the affected interaction on device. Repeat the affected visual comparisons after each measured change.

## Regression

Create a host widget test for each scenario in test/uikit/regression/. Compare against its reviewed Flutter PNG. Baseline updates apply only to regression/goldens/. Review the initial baseline and subsequent changes.

## Device comparison

Export the exact Figma node and record its source and dimensions alongside the PNG in test/uikit/figma/. Capture the corresponding state in the running Android app via integration_test/uikit/. For iOS use the same export when the design is shared. Preserve logical size and surrounding shadows, align the crop and account for device pixel ratio. Write images, measurements and device metadata under build/uikit-goldens/ as specified in README.md. Identify missing exports or device captures as pending. Report the tested platform, scenario and artifact paths.
