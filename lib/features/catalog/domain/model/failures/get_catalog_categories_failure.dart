import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCatalogCategoriesFailureType { unknown }

class GetCatalogCategoriesFailure {
  const GetCatalogCategoriesFailure.unknown([this.cause]) : type = GetCatalogCategoriesFailureType.unknown;

  final GetCatalogCategoriesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetCatalogCategoriesFailure{type: $type, cause: $cause}';
}
