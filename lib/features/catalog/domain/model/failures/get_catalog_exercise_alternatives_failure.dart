import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCatalogExerciseAlternativesFailureType { unknown }

class GetCatalogExerciseAlternativesFailure {
  const GetCatalogExerciseAlternativesFailure.unknown([this.cause])
    : type = GetCatalogExerciseAlternativesFailureType.unknown;

  final GetCatalogExerciseAlternativesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'GetCatalogExerciseAlternativesFailure{type: $type, cause: $cause}';
}
