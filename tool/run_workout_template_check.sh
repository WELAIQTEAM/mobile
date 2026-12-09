#!/usr/bin/env bash
# Run the template lifecycle against isolated responses on a physical device.
set -euo pipefail
serial=${1:?Expected an Android device serial}
target=integration_test/uikit/workout_template_device_test.dart
apk=build/app/outputs/flutter-apk/app-profile.apk
fvm flutter build apk --profile --no-pub --target="$target"
sdk=${ANDROID_HOME:-$(sed -n 's/^sdk.dir=//p' android/local.properties)}
aapt=$(find "$sdk/build-tools" -name aapt -type f | sort | tail -1)
package=$("$aapt" dump badging "$apk" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
if [[ "$package" != com.fitai.fitai.visualtest ]]; then
  echo "Unexpected test APK package: $package" >&2
  exit 1
fi
fvm flutter drive --profile --no-pub --keep-app-running -d "$serial" \
  --target="$target" --driver=test_driver/checklist_profile.dart --use-application-binary="$apk"
