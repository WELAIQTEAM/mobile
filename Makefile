.PHONY: generate release

generate:
	fvm dart run build_runner build
	fvm dart run pigeon --input pigeons/watch_sync.dart

release:
	fvm flutter build apk --release
