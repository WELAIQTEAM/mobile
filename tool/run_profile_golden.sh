#!/usr/bin/env bash
# Run a deterministic design capture without installing over the signed-in app.
set -euo pipefail
scenario=${1:?Expected home, overview or exercise_actions}
serial=${2:?Expected an Android device serial}
case "$scenario" in
  review|history|edited) owner=WorkoutJournalDetailsPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  journal) owner=WorkoutJournalPage; defines=(--dart-define-from-file=test/uikit/scenes/completion_muscles.json) ;;
  summary|leave) owner=WorkoutCompletionPage; defines=(--dart-define-from-file=test/uikit/scenes/completion_muscles.json) ;;
  home) owner=HomePage; defines=() ;;
  overview|exercise_actions) owner=WorkoutOverviewPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  active_list|active_scrolled) owner=WorkoutPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  note_empty|note_filled|note_saved|workout_video|video_journal|video_journal_scrolled|workout_rest|video_actions|journal_exercise|journal_history|finish_list|finish_video)
    owner=WorkoutPage
    fixture_dir=$(mktemp -d)
    trap 'rm -f "$fixture_dir/frame.json"; rmdir "$fixture_dir"' EXIT
    still=workout_video
    if [[ "$scenario" == workout_rest ]]; then still=workout_rest; fi
    python3 -c 'import base64,json,sys; json.dump({"videoFrame":base64.b64encode(open(sys.argv[2],"rb").read()).decode()},open(sys.argv[1],"w"))' "$fixture_dir/frame.json" "test/uikit/scenes/$still.jpg"
    defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json --dart-define-from-file="$fixture_dir/frame.json")
    ;;
  *) echo "Unknown scenario: $scenario" >&2; exit 2 ;;
esac

target="integration_test/uikit/${scenario}_device_test.dart"
apk=build/app/outputs/flutter-apk/app-profile.apk
fvm flutter build apk --profile --no-pub --target="$target" ${defines[@]+"${defines[@]}"}
sdk=${ANDROID_HOME:-$(sed -n 's/^sdk.dir=//p' android/local.properties)}
aapt=$(find "$sdk/build-tools" -name aapt -type f | sort | tail -1)
package=$("$aapt" dump badging "$apk" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
if [[ "$package" != com.fitai.fitai.visualtest ]]; then
  echo "Refusing to run a visual test APK with package ID $package" >&2
  exit 1
fi
model=$(adb -s "$serial" shell getprop ro.product.model | tr -d '\r' | tr ' -' '__')
export HOME_GOLDEN_DEVICE="$model"
export UIKIT_SCENARIO="pages/$owner/$scenario"
fvm flutter drive --profile --no-pub -d "$serial" --target="$target" --driver=test_driver/home_device.dart --use-application-binary="$apk"
python3 tool/compare_home_design.py "$model" --scenario "$UIKIT_SCENARIO"
