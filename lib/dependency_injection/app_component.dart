import 'package:fitai/features/ai_agents/dependency_injection/feature_component.dart' as agents;
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'dart:async';

import 'package:fitai/features/journal/list/calendar_reads.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/core/database/app_database.dart';
import 'package:fitai/features/catalog/dependency_injection/feature_component.dart' as catalog;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker/talker.dart';

import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/debug_http_interceptor.dart';
import 'package:fitai/core/dependency_injection/core_component.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/logging/app_log_level.dart';
import 'package:fitai/core/logging/app_logger.dart';
import 'package:fitai/core/logging/filtering_app_logger.dart';
import 'package:fitai/core/logging/sinks/talker_log_sink.dart';
import 'package:fitai/features/splash/dependency_injection/feature_component.dart' as splash;
import 'package:fitai/features/auth/data/auth_interceptor.dart';
import 'package:fitai/features/auth/dependency_injection/feature_component.dart' as auth;
import 'package:fitai/features/profile/dependency_injection/feature_component.dart' as profile;
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:fitai/features/home/dependency_injection/feature_component.dart' as home;
import 'package:fitai/features/workouts/dependency_injection/feature_component.dart' as workouts;
import 'package:fitai/features/journal/dependency_injection/feature_component.dart' as journal;
import 'package:fitai/features/progress/dependency_injection/feature_component.dart' as progress;
import 'package:fitai/router.dart';

/// Installs the app-wide graph followed by each feature graph.
void configureDependencies({
  required ApiEndpoints apiEndpoints,
  required SharedPreferences sharedPreferences,
}) {
  getIt.registerSingleton<ApiEndpoints>(apiEndpoints);
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);
  getIt.registerLazySingleton<AppDatabase>(AppDatabase.new);
  getIt.registerLazySingleton<Talker>(Talker.new);
  getIt.registerLazySingleton<AppLogger>(
    () => FilteringAppLogger(
      minimumLevel: kReleaseMode ? AppLogLevel.warning : AppLogLevel.debug,
      sinks: [TalkerLogSink(getIt<Talker>())],
    ),
  );
  getIt.registerLazySingleton<Dio>(
    () => Dio(BaseOptions(baseUrl: getIt<ApiEndpoints>().requireApiEndpoint())),
  );
  getIt.registerLazySingleton<GoRouter>(createAppRouter);
  configureCoreDependencies();
  auth.configureDependencies(
    selectSession: (subject) {
      getIt<AgentSession>().select(subject);
      final home = getIt<HomeReadSession>()..select(subject);
      getIt<ProgressReadSession>().select(subject);
      getIt<CalendarReads>().select(subject);
      getIt<PendingWorkoutStarts>().select(subject);
      if (subject != null) {
        final reads = home.reads;
        unawaited(reads.load(DateTime.now()));
        unawaited(
          getIt<StartWorkoutUseCase>().recover().then((result) {
            if (reads.closed) return;
            result?.fold((_) {}, (workout) {
              if (workout.status == 'finished') {
                reads.finished(workout);
              } else {
                reads.started(workout);
              }
            });
          }),
        );
      }
    },
  );
  getIt.registerLazySingleton<DioService>(
    () => DioService(
      client: getIt<Dio>(),
      interceptors: [
        if (kDebugMode) DebugHttpInterceptor(getIt<AppLogger>()),
        getIt<AuthInterceptor>(),
      ],
    ),
  );
  profile.configureDependencies();
  onboarding.configureDependencies();
  workouts.configureDependencies(
    discardObserver: () {
      final homeReads = getIt<HomeReadSession>().reads;
      final progressReads = getIt<ProgressReadSession>().reads;
      return (id) {
        if (homeReads.closed) return;
        getIt<CalendarReads>().invalidate();
        progressReads.invalidate();
        homeReads.discarded(id);
      };
    },
    completionObserver: () {
      final homeReads = getIt<HomeReadSession>().reads;
      final progressReads = getIt<ProgressReadSession>().reads;
      return (workout) {
        if (homeReads.closed) return;
        getIt<CalendarReads>().invalidate();
        homeReads.finished(workout);
        progressReads.invalidate();
      };
    },
  );
  journal.configureDependencies();
  progress.configureDependencies();
  catalog.configureDependencies();
  home.configureDependencies();
  agents.configureDependencies();
  splash.configureDependencies();
}
