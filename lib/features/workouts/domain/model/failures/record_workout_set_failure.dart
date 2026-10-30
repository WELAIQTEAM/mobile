import 'package:fitai/core/presentation/displayable_error.dart';

enum RecordWorkoutSetFailureType { unknown }

class RecordWorkoutSetFailure {
  const RecordWorkoutSetFailure.unknown([this.cause])
    : type = RecordWorkoutSetFailureType.unknown;

  final RecordWorkoutSetFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'RecordWorkoutSetFailure{type: $type, cause: $cause}';
}
