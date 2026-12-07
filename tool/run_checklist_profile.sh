#!/usr/bin/env bash
# Collect per-case timings without replacing the signed-in application.
set -euo pipefail
serial=${1:?Supply an Android serial}
out=build/checklist-profile
target=integration_test/uikit/checklist_profile_test.dart
apk=build/app/outputs/flutter-apk/app-profile.apk
mkdir -p "$out"
python3 - <<'PY'
import base64
import json
from pathlib import Path
scenes = Path('test/uikit/scenes')
defines = {}
for fixture in ('overview_photos', 'profile_photo', 'completion_muscles'):
    defines.update(json.loads((scenes / (fixture + '.json')).read_text()))
defines['videoFrame'] = base64.b64encode((scenes / 'workout_video.jpg').read_bytes()).decode()
Path('build/checklist-profile/fixtures.json').write_text(json.dumps(defines))
PY
if [[ ${2:-} != --use-built ]]; then
  if ! grep -q 'IntegrationTestPlugin' android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java; then
    fvm flutter pub get --offline
  fi
  fvm flutter build apk --profile --no-pub --target="$target" --dart-define-from-file="$out/fixtures.json" --dart-define="profileOnly=${2:-}"
fi
sdk=${ANDROID_HOME:-$(sed -n 's/^sdk.dir=//p' android/local.properties)}
aapt=$(find "$sdk/build-tools" -name aapt -type f | sort | tail -1)
package=$("$aapt" dump badging "$apk" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
[[ "$package" == com.fitai.fitai.visualtest ]] || { echo "Unexpected APK package: $package" >&2; exit 1; }
log="$out/run-$(date +%Y%m%d-%H%M%S).log"
echo "Device output: $log"
fvm flutter drive --profile --no-pub -d "$serial" --target="$target" --driver=test_driver/checklist_profile.dart --use-application-binary="$apk" >"$log" 2>&1
