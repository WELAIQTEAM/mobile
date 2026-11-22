/// A safe description of a failed API request, independent of the HTTP client.
enum ApiErrorType { response, network, timeout, cancelled, invalidResponse, unknown }

class ApiError {
  const ApiError({
    required this.type,
    this.code,
    this.detail,
    this.statusCode,
    this.meta = const {},
  });

  final ApiErrorType type;
  final String? code;
  final String? detail;
  final int? statusCode;
  final Map<String, String> meta;
}
