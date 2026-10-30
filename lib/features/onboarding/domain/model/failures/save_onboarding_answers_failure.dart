import 'package:fitai/core/presentation/displayable_error.dart';

enum SaveOnboardingAnswersFailureType { unknown }

class SaveOnboardingAnswersFailure {
  const SaveOnboardingAnswersFailure.unknown([this.cause])
    : type = SaveOnboardingAnswersFailureType.unknown;

  final SaveOnboardingAnswersFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'SaveOnboardingAnswersFailure{type: $type, cause: $cause}';
}
