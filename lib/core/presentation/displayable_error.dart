import 'package:equatable/equatable.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';

/// A safe message that can be rendered without exposing raw errors.
class DisplayableError extends Equatable implements Exception {
  const DisplayableError({required this.message, this.title = '', this.code});

  factory DisplayableError.fromCause({
    required Object? cause,
    required String message,
    String title = '',
  }) {
    final response = cause is RestApiErrorResponse ? cause : null;
    final detail = response?.detail;
    final code = response?.code;
    return DisplayableError(
      title: title,
      message: detail is String && detail.trim().isNotEmpty ? detail : message,
      code: code is String && code.trim().isNotEmpty ? code : null,
    );
  }

  final String title;
  final String message;
  final String? code;

  @override
  List<Object?> get props => [title, message, code];
}
