#!/usr/bin/env bash
# Run a deterministic design capture without installing over the signed-in app.
set -euo pipefail
scenario=${1:?Expected home, overview or exercise_actions}
serial=${2:?Expected an Android device serial}
category=pages
case "$scenario" in
  bar_chart) category=components; owner=UiKitBarChart; defines=() ;;
  set_states) category=components; owner=UiKitSetRow; defines=() ;;
  review|history|edited) owner=WorkoutJournalDetailsPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  all_workouts) owner=AllWorkoutsPage; defines=() ;;
  journal) owner=WorkoutJournalPage; defines=() ;;
  share) owner=WorkoutJournalDetailsPage; defines=() ;;
  home_done) owner=HomePage; defines=() ;;
  summary|summary_viewport|leave) owner=WorkoutCompletionPage; defines=(--dart-define-from-file=test/uikit/scenes/completion_muscles.json) ;;
  exercise_progress) owner=ExerciseProgressPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  account_deletion|profile_settings) owner=ProfileSettingsPage; defines=(--dart-define-from-file=test/uikit/scenes/profile_photo.json) ;;
  splash) owner=SplashPage; defines=() ;;
  ai_agents) owner=AiAgentsPage; defines=() ;;
  coach_selection) owner=CoachSelectionPage; defines=() ;;
  agent_setup) owner=AgentSetupPage; defines=() ;;
  welcome) owner=FirstOpenPage; defines=() ;;
  profile_multiple) owner=ProfilePage; defines=(--dart-define=multiplePrograms=true --dart-define-from-file=test/uikit/scenes/profile_photo.json) ;;
  profile) owner=ProfilePage; defines=(--dart-define-from-file=test/uikit/scenes/profile_photo.json) ;;
  all_exercises) owner=AllExercisesPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  progress|progress_visual) owner=ProgressPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  sets-per-muscle|sets|volume) owner=MetricDetailPage; defines=(--dart-define="metric=$scenario") ;;
  new_program) owner=NewProgramPage; defines=() ;;
  home) owner=HomePage; defines=(--dart-define=visualOnly=true) ;;
  reorder|reorder_viewport|drag_inner|split) owner=WorkoutReorderPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  replacement) owner=WorkoutReplaceExercisePage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json --dart-define-from-file=test/uikit/scenes/replacement_photos.json) ;;
  overview|exercise_actions) owner=WorkoutOverviewPage; defines=(--dart-define=visualOnly=true --dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  active_complete|active_leave|active_rest|active_start|active_list|active_scrolled|list_exercise|list_sessions) owner=WorkoutPage; defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json) ;;
  technique|note_empty|note_filled|note_saved|workout_video|video_journal|video_journal_scrolled|workout_rest|video_actions|journal_exercise|finish_list|finish_video)
    owner=WorkoutPage
    if [[ "$scenario" == technique ]]; then owner=ExerciseViewerPage; fi
    fixture_dir=$(mktemp -d)
    trap 'rm -f "$fixture_dir/frame.json"; rmdir "$fixture_dir"' EXIT
    still=workout_video.jpg
    if [[ "$scenario" == workout_video || "$scenario" == technique ]]; then still=workout_video_round.webp; fi
    if [[ "$scenario" == workout_rest ]]; then still=workout_video_overview.webp; fi
    python3 -c 'import base64,json,sys; json.dump({"videoFrame":base64.b64encode(open(sys.argv[2],"rb").read()).decode()},open(sys.argv[1],"w"))' "$fixture_dir/frame.json" "test/uikit/scenes/$still"
    defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json --dart-define-from-file="$fixture_dir/frame.json")
    ;;
  *) echo "Unknown scenario: $scenario" >&2; exit 2 ;;
esac

if [[ "$scenario" == overview && ${3:-} == --profile-scroll ]]; then
  defines=(--dart-define-from-file=test/uikit/scenes/overview_photos.json)
fi
target="integration_test/uikit/${scenario}_device_test.dart"
if [[ "$scenario" == progress_visual ]]; then scenario=progress; target=integration_test/uikit/progress_device_test.dart; defines+=(--dart-define=visualOnly=true); fi
if [[ "$scenario" == profile_multiple ]]; then target=integration_test/uikit/profile_device_test.dart; fi
if [[ "$scenario" == all_exercises && ${3:-} == --visual-only ]]; then defines+=(--dart-define=visualOnly=true); fi
if [[ "$owner" == MetricDetailPage ]]; then
  target=integration_test/uikit/progress_metric_device_test.dart
  if [[ ${3:-} == --visual-only ]]; then defines+=(--dart-define=visualOnly=true); fi
fi
if [[ "$scenario" == account_deletion ]]; then
  target=integration_test/uikit/profile_settings_device_test.dart
  defines+=(--dart-define=accountDeletionOnly=true)
fi
apk=build/app/outputs/flutter-apk/app-profile.apk
# A preceding release build can leave the Android registrant without dev plugins.
if ! grep -q 'IntegrationTestPlugin' android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java; then
  fvm flutter pub get --offline
fi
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
export UIKIT_SCENARIO="$category/$owner/$scenario"
driver=test_driver/home_device.dart
if [[ "$scenario" == ai_agents ]]; then driver=test_driver/ai_agents_device.dart; fi
if [[ "$owner" == ProfileSettingsPage ]]; then driver=test_driver/profile_settings_device.dart; fi
fvm flutter drive --profile --no-pub -d "$serial" --target="$target" --driver="$driver" --use-application-binary="$apk"
if [[ "$scenario" == ai_agents ]]; then
  for frame in AiAgentsPage/ai_agents AgentProgramsPage/agent_programs AgentProgramsPage/agent_empty AgentProgramPage/agent_program; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$frame"
  done
elif [[ "$scenario" == replacement ]]; then
  for frame in replacement selected search; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$owner/$frame"
  done
elif [[ "$scenario" == account_deletion ]]; then
  for frame in privacy delete; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$owner/$frame"
  done
elif [[ "$scenario" == profile_settings ]]; then
  for frame in edit program reminders membership privacy units agents logout delete; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$owner/$frame"
  done
elif [[ "$scenario" == technique ]]; then
  for frame in exercise_viewer technique technique_tips; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$owner/$frame"
  done
elif [[ "$scenario" == bar_chart ]]; then
  for frame in week week_selected history; do
    python3 tool/compare_home_design.py "$model" --scenario "$category/$owner/$frame"
  done
elif [[ "$scenario" == journal ]]; then
  for frame in journal calendar_done calendar_empty calendar_planned calendar_future_empty; do
    python3 tool/compare_home_design.py "$model" --scenario "pages/$owner/$frame"
  done
else
  python3 tool/compare_home_design.py "$model" --scenario "$UIKIT_SCENARIO"
fi
