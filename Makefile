.PHONY: generate release uikit-capture uikit-compare

UIKIT_TEST ?= test/uikit/

generate:
	fvm dart run build_runner build
	fvm dart run pigeon --input pigeons/watch_sync.dart

release: generate
	fvm flutter build apk --release

uikit-capture:
	fvm flutter test --dart-define=UIKIT_GOLDENS=true --update-goldens $(UIKIT_TEST)

uikit-compare:
	fvm flutter test --dart-define=UIKIT_GOLDENS=true $(UIKIT_TEST)

# Capture production UI in both modes, refresh design comparisons, then guard
# against any content change relative to the frozen local Flutter reference.
.PHONY: workout-screen-audit
workout-screen-audit:
	fvm flutter test --no-pub --dart-define=UIKIT_GOLDENS=true --update-goldens --name 'workout screen audit' test/uikit/active_workout_golden_test.dart
	python3 tool/golden_report.py test/uikit/.goldens/pages/WorkoutListView/workout_styled_comparison.png
	python3 tool/golden_report.py test/uikit/.goldens/pages/WorkoutListView/workout_flat_comparison.png
	python3 tool/workout_screen_audit.py

# --update-goldens writes only *_flutter.png using the FitAI comparator.
# The report exits non-zero on a screen mismatch or a changed/missing flat control.
.PHONY: screen-audit screen-audit-report
screen-audit:
	fvm flutter test --no-pub --concurrency=3 --dart-define=UIKIT_GOLDENS=true --update-goldens test/uikit/
	$(MAKE) screen-audit-report

screen-audit-report:
	python3 tool/screen_audit.py

.PHONY: typography-audit
typography-audit:
	fvm flutter test --no-pub --concurrency=4 --dart-define=UIKIT_GOLDENS=true --dart-define=UIKIT_TYPOGRAPHY=true --update-goldens test/uikit/
	python3 tool/typography_audit.py
