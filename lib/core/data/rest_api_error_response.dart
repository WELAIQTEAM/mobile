import 'package:fitai/core/data/json_values.dart';

/// Keeps the backend error payload available to feature failure mappers.
class RestApiErrorResponse {
  const RestApiErrorResponse({required this.data, this.detail});

  final Object? data;
  final Object? detail;

  factory RestApiErrorResponse.fromData(Object? data) {
    if (data is! Map) return RestApiErrorResponse(data: data);
    final json = jsonObject(data);
    return RestApiErrorResponse(data: data, detail: json['detail']);
  }
}
