import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_navigator.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_presentation_view_state.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_view_model.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/home/new_program/new_program_navigator.dart';
import 'package:fitai/features/home/new_program/new_program_presentation_view_state.dart';
import 'package:fitai/features/home/new_program/new_program_view_model.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Response = Either<ListProgramsFailure, List<TrainingProgram>>;

class _Repository extends Fake implements ProgramRepository {
  final pending = <Completer<_Response>>[];
  @override
  Future<_Response> byAuthor(String provider) {
    expect(provider, 'claude');
    final next = Completer<_Response>();
    pending.add(next);
    return next.future;
  }
}

class _Navigator extends Fake implements AgentProgramsNavigator, NewProgramNavigator {
  final errors = <DisplayableError>[];
  @override
  void error(DisplayableError error) => errors.add(error);
  (CoachAssistant, String)? opened;
  @override
  Future<bool> openAssistant(CoachAssistant assistant, String prompt) async {
    opened = (assistant, prompt);
    return true;
  }
}

void main() {
  test('Keep the snapshot during refresh and report failures only for the current screen', () async {
    final repo = _Repository();
    final navigator = _Navigator();
    final vm = AgentProgramsViewModel(
      const AgentProgramsPresentationViewState(null),
      navigator,
      CoachAssistant.claude,
      repo,
    );
    const failure = ListProgramsFailure.unknown(ApiError(type: ApiErrorType.network, detail: 'private'));
    final first = vm.refresh();
    expect(vm.state.programs, isNull);
    repo.pending.last.complete(right([]));
    await first;
    final previous = vm.state;
    expect(previous.programs, isEmpty);
    final second = vm.refresh();
    expect(vm.state, same(previous));
    repo.pending.last.complete(left(failure));
    await second;
    expect(vm.state, same(previous));
    expect(navigator.errors.single.message, isNot(contains('private')));
    final late = vm.refresh();
    vm.hide();
    repo.pending.last.complete(left(failure));
    await late;
    expect(navigator.errors, hasLength(1));
    final closed = vm.refresh();
    await vm.close();
    repo.pending.last.complete(left(failure));
    await closed;
    expect(navigator.errors, hasLength(1));
  });
  testWidgets('Copy resets after seven seconds and Share receives the selected goal', (tester) async {
    final nav = _Navigator();
    final vm = NewProgramViewModel(
      const NewProgramPresentationViewState(goal: TrainingGoal.run, assistant: CoachAssistant.other),
      nav,
    );
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    vm.select(TrainingGoal.mobility);
    await vm.copyPrompt();
    expect(copied, contains('mobility'));
    await vm.openChat();
    expect(nav.opened, (CoachAssistant.other, copied));
    await tester.pump(const Duration(seconds: 6));
    expect(vm.state.copied, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(vm.state.copied, isFalse);
    await vm.close();
  });
}
