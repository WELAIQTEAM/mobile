import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

class CatalogExerciseSummaryJsonMapper {
  const CatalogExerciseSummaryJsonMapper._();

  static List<CatalogExerciseSummary> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static CatalogExerciseSummary map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['img_url']);
    return CatalogExerciseSummary(
      id: requiredString(json, 'id'),
      name: requiredString(json, 'name'),
      categoryId: requiredInt(json, 'category_id'),
      measurementType: requiredString(json, 'measurement_type'),
      imgUrl: json['img_url'] as String?,
    );
  }
}
