import 'package:fitai/core/data/jsonable.dart';

class WorkoutHistoryQuery implements Jsonable {
  const WorkoutHistoryQuery({
    required this.startedFromMs,
    required this.startedToMs,
    required this.limit,
    required this.offset,
  });

  final int startedFromMs;
  final int startedToMs;
  final int limit;
  final int offset;

  @override
  Map<String, dynamic> toJson() => {
    'started_from_ms': startedFromMs,
    'started_to_ms': startedToMs,
    'limit': limit,
    'offset': offset,
  };
}
