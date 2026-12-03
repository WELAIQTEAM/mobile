import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

abstract interface class CoachSelectionViewState {
  CoachAssistant get assistant;
}

class CoachSelectionPresentationViewState implements CoachSelectionViewState {
  const CoachSelectionPresentationViewState(this.assistant);
  factory CoachSelectionPresentationViewState.initial(CoachSelectionInitialParams params) =>
      CoachSelectionPresentationViewState(params.assistant);

  @override
  final CoachAssistant assistant;

  CoachSelectionPresentationViewState copyWith({required CoachAssistant assistant}) =>
      CoachSelectionPresentationViewState(assistant);
}
