import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/data/rest_api_transport_failure.dart';
import 'package:fitai/core/domain/model/api_error.dart';

/// Converts failures at the REST boundary without exposing the HTTP client.
ApiError mapApiError(Object? cause) {
  if (cause is RestApiErrorResponse) {
    return ApiError(
      type: ApiErrorType.response,
      code: cause.code,
      detail: cause.detail,
      statusCode: cause.statusCode,
      meta: Map.unmodifiable(cause.meta),
    );
  }
  if (cause is RestApiTransportFailure) {
    return ApiError(
      type: switch (cause.type) {
        RestApiTransportFailureType.timeout => ApiErrorType.timeout,
        RestApiTransportFailureType.offline => ApiErrorType.network,
        RestApiTransportFailureType.cancelled => ApiErrorType.cancelled,
        RestApiTransportFailureType.responseParsing => ApiErrorType.invalidResponse,
        RestApiTransportFailureType.unknown => ApiErrorType.unknown,
      },
    );
  }
  return const ApiError(type: ApiErrorType.unknown);
}
