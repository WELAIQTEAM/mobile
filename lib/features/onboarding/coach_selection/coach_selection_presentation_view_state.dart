import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

abstract interface class CoachSelectionViewState {}

class CoachSelectionPresentationViewState implements CoachSelectionViewState {
  const CoachSelectionPresentationViewState();
  factory CoachSelectionPresentationViewState.initial(CoachSelectionInitialParams params) =>
      const CoachSelectionPresentationViewState();
}
