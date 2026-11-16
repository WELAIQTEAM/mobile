import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';

enum SaveProfileFailureType { unknown }

class SaveProfileFailure {
  const SaveProfileFailure.unknown([this.cause]) : type = SaveProfileFailureType.unknown;

  final SaveProfileFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause is ProfileFailure ? (cause as ProfileFailure).cause : cause,
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() => 'SaveProfileFailure{type: $type, cause: $cause}';
}
