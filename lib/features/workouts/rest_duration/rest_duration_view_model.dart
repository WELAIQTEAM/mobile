import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_navigator.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_presentation_view_state.dart';

class RestDurationViewModel extends AppCubit<RestDurationViewState> {
  RestDurationViewModel(super.initialState, this._navigator);

  final RestDurationNavigator _navigator;
  RestDurationPresentationViewState get _current => state as RestDurationPresentationViewState;

  void selectDuration(Duration duration) => emit(_current.copyWith(selectedDuration: duration));

  void save() => _navigator.close(_current.selectedDuration);
}
