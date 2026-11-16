import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCatalogExercisesFailureType { unknown }

class GetCatalogExercisesFailure {
  const GetCatalogExercisesFailure.unknown([this.cause]) : type = GetCatalogExercisesFailureType.unknown;

  final GetCatalogExercisesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetCatalogExercisesFailure{type: $type, cause: $cause}';
}
