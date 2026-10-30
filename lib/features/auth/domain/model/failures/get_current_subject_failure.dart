import 'package:fitai/core/presentation/displayable_error.dart';

enum GetCurrentSubjectFailureType { unknown }

class GetCurrentSubjectFailure {
  const GetCurrentSubjectFailure.unknown([this.cause])
    : type = GetCurrentSubjectFailureType.unknown;

  final GetCurrentSubjectFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetCurrentSubjectFailure{type: $type, cause: $cause}';
}
