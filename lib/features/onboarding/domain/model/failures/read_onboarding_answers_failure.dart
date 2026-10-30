import 'package:fitai/core/presentation/displayable_error.dart';

enum ReadOnboardingAnswersFailureType { unknown }

class ReadOnboardingAnswersFailure {
  const ReadOnboardingAnswersFailure.unknown([this.cause])
    : type = ReadOnboardingAnswersFailureType.unknown;

  final ReadOnboardingAnswersFailureType type;
  final Object? cause;

  DisplayableError displayableError() => const DisplayableError(
    message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
  );

  @override
  String toString() =>
      'ReadOnboardingAnswersFailure{type: $type, cause: $cause}';
}
