import 'package:fitai/core/database/app_database.dart';
import 'package:fitai/features/catalog/dependency_injection/feature_component.dart' as catalog;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker/talker.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/dio_service.dart';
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
  auth.configureDependencies();
  getIt.registerLazySingleton<DioService>(
    () => DioService(
      client: getIt<Dio>(),
      interceptors: [
        if (kDebugMode)
          TalkerDioLogger(
            talker: getIt<Talker>(),
            settings: const TalkerDioLoggerSettings(
              printRequestData: false,
              printRequestHeaders: false,
              printResponseData: true,
              printErrorData: true,
              printErrorHeaders: false,
              printErrorMessage: true,
              printResponseTime: true,
            ),
          ),
        getIt<AuthInterceptor>(),
      ],
    ),
  );
  profile.configureDependencies();
  onboarding.configureDependencies();
  workouts.configureDependencies();
  journal.configureDependencies();
  progress.configureDependencies();
  catalog.configureDependencies();
  home.configureDependencies();
  splash.configureDependencies();
}
