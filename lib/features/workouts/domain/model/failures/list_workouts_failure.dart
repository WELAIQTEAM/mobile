import 'package:fitai/core/presentation/displayable_error.dart';

enum ListWorkoutsFailureType { unknown }

class ListWorkoutsFailure {
  const ListWorkoutsFailure.unknown([this.cause])
    : type = ListWorkoutsFailureType.unknown;

  final ListWorkoutsFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'ListWorkoutsFailure{type: $type, cause: $cause}';
}
