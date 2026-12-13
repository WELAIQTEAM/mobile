import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_navigator.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_presentation_view_state.dart';

class ExerciseViewerViewModel extends AppCubit<ExerciseViewerViewState> {
  ExerciseViewerViewModel(super.initialState, this._params, this._navigator);
  final ExerciseViewerInitialParams _params;
  final ExerciseViewerNavigator _navigator;
  void navigateBack() => _navigator.close();
  void selectMode(bool technique) {
    if (state.technique != technique) safeEmit(state.copyWith(technique: technique));
  }

  Future<void> showActions() async {
    if (_params.item == null) return;
    final action = await _navigator.actions(_params);
    if (action != null) safeCall(_navigator)?.close(action);
  }
}
