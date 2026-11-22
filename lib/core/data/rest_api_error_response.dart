/// Safely parsed fields from an HTTP error returned by the application API.
class RestApiErrorResponse {
  const RestApiErrorResponse({
    this.detail,
    this.code,
    this.meta = const {},
    this.statusCode,
  });

  final String? detail;
  final String? code;
  final Map<String, String> meta;
  final int? statusCode;

  String? metaString(String key) => meta[key];

  factory RestApiErrorResponse.fromData(Object? data, {int? statusCode}) {
    if (data is! Map) return RestApiErrorResponse(statusCode: statusCode);
    final rawMeta = data['meta'];
    // A malformed meta object is ignored as a whole, rather than partially
    // trusting values that do not conform to the API contract.
    final meta =
        rawMeta is Map && rawMeta.keys.every((key) => key is String) && rawMeta.values.every((value) => value is String)
        ? Map<String, String>.unmodifiable(rawMeta.cast<String, String>())
        : const <String, String>{};
    return RestApiErrorResponse(
      detail: data['detail'] is String ? data['detail'] as String : null,
      code: data['code'] is String ? data['code'] as String : null,
      meta: meta,
      statusCode: statusCode,
    );
  }
}
