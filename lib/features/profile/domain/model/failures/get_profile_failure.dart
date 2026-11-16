import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';

enum GetProfileFailureType { unknown }

class GetProfileFailure {
  const GetProfileFailure.unknown([this.cause]) : type = GetProfileFailureType.unknown;

  final GetProfileFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause is ProfileFailure ? (cause as ProfileFailure).cause : cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'GetProfileFailure{type: $type, cause: $cause}';
}
