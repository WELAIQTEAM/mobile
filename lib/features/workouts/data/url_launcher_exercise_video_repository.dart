import 'package:dartz/dartz.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_video_repository.dart';

class UrlLauncherExerciseVideoRepository implements ExerciseVideoRepository {
  const UrlLauncherExerciseVideoRepository();

  @override
  Future<Either<Object, Unit>> open(String url) => captureRepository<Object, Unit>(() async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) throw StateError('No application can open the video URL.');
    return unit;
  }, (error) => error);
}
