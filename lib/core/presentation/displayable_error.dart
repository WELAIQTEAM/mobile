import 'package:equatable/equatable.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/domain/model/api_error.dart';

/// A safe message that can be rendered without exposing raw errors.
class DisplayableError extends Equatable implements Exception {
  const DisplayableError({required this.message, this.title = '', this.code, this.cancelled = false});

  factory DisplayableError.fromCause({
    required Object? cause,
    required String message,
    String title = '',
  }) {
    final response = cause is RestApiErrorResponse ? cause : null;
    final apiError = cause is ApiError ? cause : null;
    final code = apiError?.code ?? response?.code;
    return DisplayableError(
      title: title,
      message: message,
      cancelled: apiError?.type == ApiErrorType.cancelled,
      code: code != null && code.trim().isNotEmpty ? code : null,
    );
  }

  final String title;
  final String message;
  final String? code;
  final bool cancelled;

  @override
  List<Object?> get props => [title, message, code, cancelled];
}
