import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/domain/model/failures/get_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';

const _signIn = 'Please sign in again.';

extension AgentError on LoadConnectedAgentsFailure {
  DisplayableError get display => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      LoadConnectedAgentsFailureType.unauthenticated => _signIn,
      LoadConnectedAgentsFailureType.unknown => 'Could not load AI agents.',
    },
  );
}

extension ProgramsError on ListProgramsFailure {
  DisplayableError get display => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      ListProgramsFailureType.unauthenticated => _signIn,
      ListProgramsFailureType.unknown => 'Could not load programs.',
    },
  );
}

extension ProgramError on GetProgramFailure {
  DisplayableError get display => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      GetProgramFailureType.unauthenticated => _signIn,
      GetProgramFailureType.missing => 'This program is no longer available.',
      GetProgramFailureType.unknown => 'Could not load the program.',
    },
  );
}
