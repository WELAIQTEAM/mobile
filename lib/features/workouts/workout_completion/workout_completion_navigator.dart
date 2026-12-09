import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_leave_sheet.dart';
import 'dart:ui' show Rect;
import 'package:share_plus/share_plus.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';

class WorkoutCompletionNavigator {
  const WorkoutCompletionNavigator(this._navigator);
  final AppNavigator _navigator;
  Future<WorkoutPromptChoice?> confirmExit() => _navigator.showSheet(showWorkoutCompletionLeaveSheet);

  void close([WorkoutCompletionResult? result]) {
    if (_navigator.canPop) {
      _navigator.pop(result);
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  Future<void> share(String text, Rect origin) async {
    await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
  }

  void openHome() => _navigator.go(HomeRoute.path, extra: const HomeInitialParams());

  void showError(DisplayableError error) => _navigator.showError(error);
}
