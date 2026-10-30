import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/workouts/data/mappers/pending_set_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/completion_preview.dart';

class CompletionPreviewJsonMapper {
  const CompletionPreviewJsonMapper._();

  static CompletionPreview map(Object? data) {
    final json = jsonObject(data);
    return CompletionPreview(
      exercises: jsonArray(json['exercises']).cast<String>().toList(growable: false),
      sets: PendingSetJsonMapper.mapList(json['sets']),
      emptyAdded: jsonArray(json['empty_added']).cast<String>().toList(growable: false),
    );
  }
}
