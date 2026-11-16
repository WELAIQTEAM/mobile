import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCatalogExerciseFailureType { unknown }

class GetCatalogExerciseFailure {
  const GetCatalogExerciseFailure.unknown([this.cause]) : type = GetCatalogExerciseFailureType.unknown;

  final GetCatalogExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetCatalogExerciseFailure{type: $type, cause: $cause}';
}
