.PHONY: generate release

generate:
	fvm dart run build_runner build
	fvm dart run pigeon --input pigeons/watch_sync.dart

release: generate
	fvm flutter build apk --release
