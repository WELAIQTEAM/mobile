Map<String, dynamic> jsonObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.map((key, value) => MapEntry('$key', value));
  throw const FormatException('Expected a JSON object.');
}

List<dynamic> jsonArray(Object? value) {
  if (value is List) return value;
  throw const FormatException('Expected a JSON array.');
}

String requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected string field: $key.');
}

int requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw FormatException('Expected integer field: $key.');
}

num? optionalNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value;
  throw FormatException('Expected numeric field: $key.');
}

void requireJsonFields(Map<String, dynamic> json, Iterable<String> keys) {
  for (final key in keys) {
    if (!json.containsKey(key)) {
      throw FormatException('Missing required field: $key.');
    }
  }
}
