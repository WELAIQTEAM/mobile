import 'package:fitai/core/data/json_values.dart';

class SavedProfileIdJsonMapper {
  const SavedProfileIdJsonMapper._();

  static String map(Object? data) => requiredString(jsonObject(data), 'id');
}
