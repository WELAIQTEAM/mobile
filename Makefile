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
