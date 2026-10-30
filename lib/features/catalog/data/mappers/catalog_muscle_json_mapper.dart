import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

class CatalogMuscleJsonMapper {
  const CatalogMuscleJsonMapper._();

  static List<CatalogMuscle> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static CatalogMuscle map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['parent_muscle_id']);
    return CatalogMuscle(
      id: requiredInt(json, 'id'),
      parentMuscleId: json['parent_muscle_id'] as int?,
      name: requiredString(json, 'name'),
    );
  }
}
