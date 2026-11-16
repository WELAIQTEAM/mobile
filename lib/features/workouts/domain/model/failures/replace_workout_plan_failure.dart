import 'package:fitai/core/presentation/displayable_error.dart';

enum ReplaceWorkoutPlanFailureType { unknown }

class ReplaceWorkoutPlanFailure {
  const ReplaceWorkoutPlanFailure.unknown([this.cause]) : type = ReplaceWorkoutPlanFailureType.unknown;

  final ReplaceWorkoutPlanFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'ReplaceWorkoutPlanFailure{type: $type, cause: $cause}';
}
