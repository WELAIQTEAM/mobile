import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/home/new_program/new_program_navigator.dart';
import 'package:fitai/features/home/new_program/new_program_presentation_view_state.dart';
import 'package:flutter/services.dart';

class NewProgramViewModel extends AppCubit<NewProgramViewState> {
  NewProgramViewModel(super.initialState, this._navigator);
  final NewProgramNavigator _navigator;
  NewProgramPresentationViewState get _current => state as NewProgramPresentationViewState;
  void back() => _navigator.back();
  void select(TrainingGoal goal) => emit(_current.copyWith(goal: goal, copied: false));
  Future<void> copyPrompt() async {
    final selected = state;
    try {
      await Clipboard.setData(ClipboardData(text: selected.prompt));
      if (identical(state, selected)) safeEmit(_current.copyWith(copied: true));
    } on PlatformException {
      safeCall(_navigator)?.showError('Could not copy the prompt.');
    }
  }

  Future<void> openChat() async {
    try {
      if (await _navigator.openChat()) return;
    } on PlatformException {
      /* Report through the shared presenter. */
    }
    safeCall(_navigator)?.showError('Could not open ChatGPT.');
  }
}
