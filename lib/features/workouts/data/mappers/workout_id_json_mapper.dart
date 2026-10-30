import 'package:fitai/core/data/json_values.dart';

class WorkoutIdJsonMapper {
  const WorkoutIdJsonMapper._();

  static String map(Object? data) => requiredString(jsonObject(data), 'id');
}
