import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/failures/save_profile_failure.dart';

extension GetProfileFailureDisplay on GetProfileFailure {
  DisplayableError displayableError() => switch (type) {
    GetProfileFailureType.notFound || GetProfileFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}

extension SaveProfileFailureDisplay on SaveProfileFailure {
  DisplayableError displayableError() => switch (type) {
    SaveProfileFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
