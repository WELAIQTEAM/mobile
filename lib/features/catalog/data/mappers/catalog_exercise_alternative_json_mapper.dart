import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

class CatalogExerciseAlternativeJsonMapper {
  const CatalogExerciseAlternativeJsonMapper._();

  static List<CatalogExerciseAlternative> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static CatalogExerciseAlternative map(Object? data) {
    final json = jsonObject(data);
    return CatalogExerciseAlternative(
      id: requiredString(json, 'id'),
      name: requiredString(json, 'name'),
      measurementType: requiredString(json, 'measurement_type'),
      position: requiredInt(json, 'position'),
    );
  }
}
