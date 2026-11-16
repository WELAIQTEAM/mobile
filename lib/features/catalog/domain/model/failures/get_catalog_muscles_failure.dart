import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCatalogMusclesFailureType { unknown }

class GetCatalogMusclesFailure {
  const GetCatalogMusclesFailure.unknown([this.cause]) : type = GetCatalogMusclesFailureType.unknown;

  final GetCatalogMusclesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetCatalogMusclesFailure{type: $type, cause: $cause}';
}
