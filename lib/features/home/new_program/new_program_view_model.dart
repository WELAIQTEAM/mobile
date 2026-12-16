import 'dart:async';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/home/new_program/new_program_navigator.dart';
import 'package:fitai/features/home/new_program/new_program_presentation_view_state.dart';
import 'package:flutter/services.dart';

class NewProgramViewModel extends AppCubit<NewProgramViewState> {
  NewProgramViewModel(super.initialState, this._navigator);
  final NewProgramNavigator _navigator;
  NewProgramPresentationViewState get _current => state as NewProgramPresentationViewState;
  Timer? _timer;
  @override
  void onClose() => _timer?.cancel();
  void back() => _navigator.back();
  void select(TrainingGoal goal) => emit(_current.copyWith(goal: goal, copied: false));
  Future<void> copyPrompt() async {
    final selected = state;
    try {
      await Clipboard.setData(ClipboardData(text: selected.prompt));
      if (!identical(state, selected) || safeCall(_navigator) == null) return;
      _timer?.cancel();
      safeEmit(_current.copyWith(copied: true));
      _timer = Timer(const Duration(seconds: 7), () => safeEmit(_current.copyWith(copied: false)));
    } on PlatformException {
      safeCall(_navigator)?.showError('Could not copy the prompt.');
    }
  }

  Future<void> openChat() async {
    try {
      if (await _navigator.openAssistant(state.assistant, state.prompt)) return;
    } on PlatformException {
      /* Report through the shared presenter. */
    }
    safeCall(_navigator)?.showError('Could not open the assistant.');
  }
}
