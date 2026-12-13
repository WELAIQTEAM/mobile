import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

class CatalogExerciseAlternativeJsonMapper {
  const CatalogExerciseAlternativeJsonMapper._();

  static List<CatalogExerciseAlternative> mapList(Object? data) => jsonArray(data).map(map).toList(growable: false);

  static CatalogExerciseAlternative map(Object? data) {
    final json = jsonObject(data);
    String? optional(String key) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    return CatalogExerciseAlternative(
      imageUrl: optional('img_url'),
      primaryMuscle: optional('primary_muscle'),
      categoryName: optional('category_name'),
      equipment: optional('equipment'),
      categoryId: json['category_id'] is int ? json['category_id'] as int : null,
      id: requiredString(json, 'id'),
      name: requiredString(json, 'name'),
      measurementType: requiredString(json, 'measurement_type'),
      position: requiredInt(json, 'position'),
    );
  }
}
