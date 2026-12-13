import 'package:fitai/core/domain/model/api_error.dart';

enum PreviewReplacementFailureType { missingExercise, invalidReplacement, missingTemplate, incompatible, unknown }

class PreviewReplacementFailure {
  const PreviewReplacementFailure.missingExercise(this.error) : type = PreviewReplacementFailureType.missingExercise;
  const PreviewReplacementFailure.invalidReplacement(this.error)
    : type = PreviewReplacementFailureType.invalidReplacement;
  const PreviewReplacementFailure.missingTemplate(this.error) : type = PreviewReplacementFailureType.missingTemplate;
  const PreviewReplacementFailure.incompatible(this.error) : type = PreviewReplacementFailureType.incompatible;
  const PreviewReplacementFailure.unknown(this.error) : type = PreviewReplacementFailureType.unknown;

  final PreviewReplacementFailureType type;
  final ApiError error;
}
