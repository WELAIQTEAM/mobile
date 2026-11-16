import 'package:fitai/core/data/json_values.dart';

/// Keeps the backend error payload available to feature failure mappers.
class RestApiErrorResponse {
  const RestApiErrorResponse({
    required this.data,
    this.detail,
    this.code,
    this.statusCode,
  });

  final Object? data;
  final Object? detail;
  final Object? code;
  final int? statusCode;

  factory RestApiErrorResponse.fromData(Object? data, {int? statusCode}) {
    if (data is! Map) {
      return RestApiErrorResponse(data: data, statusCode: statusCode);
    }
    final json = jsonObject(data);
    return RestApiErrorResponse(
      data: data,
      detail: json['detail'],
      code: json['code'],
      statusCode: statusCode,
    );
  }
}
