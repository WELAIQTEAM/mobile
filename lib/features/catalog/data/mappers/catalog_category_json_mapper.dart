import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';

class CatalogCategoryJsonMapper {
  const CatalogCategoryJsonMapper._();

  static List<CatalogCategory> mapList(Object? data) =>
      jsonArray(data).map(map).toList(growable: false);

  static CatalogCategory map(Object? data) {
    final json = jsonObject(data);
    requireJsonFields(json, const ['parent_category_id']);
    return CatalogCategory(
      id: requiredInt(json, 'id'),
      parentCategoryId: json['parent_category_id'] as int?,
      name: requiredString(json, 'name'),
    );
  }
}
