import 'package:dartz/dartz.dart' show Either, Option, right, none;
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/ai_agents/dependency_injection/feature_component.dart' as agents;
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/dependency_injection/feature_component.dart' as home;
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) async => right([]);
}

class _Home extends Fake implements LoadHomeUseCase {
  @override
  Future<Either<LoadHomeFailure, Option<HomeLiveWorkout>>> live() async => right(none());
  @override
  Future<Either<LoadHomeFailure, HomeContent>> execute({String? programId, required DateTime date}) async =>
      right(const HomeContent(workouts: []));
}

Future<void> agentFlow(WidgetTester tester, {Future<void> Function(String, Future<void> Function())? measure}) async {
  final router = createAppRouter();
  final clients = ['chatgpt', 'chatgpt', 'claude'];
  final requests = <RequestOptions>[];
  const base = {
    'duration_weeks': 4,
    'counts': {'total': 0, 'finished': 0},
    'phases': [],
    'created_by': 'chatgpt',
    'original_prompt_preview': 'First request',
  };
  final programs = [
    {...base, 'id': 'draft', 'title': 'Starter', 'status': 'draft'},
    {...base, 'id': 'active', 'title': 'Strength', 'status': 'active'},
    for (int i = 0; i < 10; i++) {...base, 'id': 'extra$i', 'title': 'Plan $i', 'status': 'draft'},
  ];
  final service = DioService(
    client: Dio(BaseOptions(baseUrl: 'https://example.test')),
    interceptors: [
      InterceptorsWrapper(
        onRequest: (r, h) {
          requests.add(r);
          final data = switch (r.path) {
            '/api/v1/me/agents' => {
              'agents': [
                for (final (index, provider) in clients.indexed)
                  {'client_id': 'id$index', 'provider': provider, 'last_seen_at': '2026-10-12T00:00:00Z'},
              ],
            },
            '/api/v1/programs' => programs,
            '/api/v1/programs/draft' => {
              ...programs.first,
              'original_prompt': 'Initial request',
              'changes': [
                {
                  'prompt': 'Make it easier',
                  'provider': 'claude',
                  'summary': 'Reduced load',
                  'created_at': '2026-10-13T00:00:00Z',
                },
              ],
            },
            _ => throw StateError(r.path),
          };
          h.resolve(Response<dynamic>(requestOptions: r, statusCode: 200, data: data));
        },
      ),
    ],
  );
  getIt
    ..registerSingleton<DioService>(service)
    ..registerSingleton<AppNavigator>(AppNavigator(router))
    ..registerSingleton<LoadWorkoutHistoryUseCase>(_History());
  agents.configureDependencies();
  onboarding.configureDependencies();
  home.configureDependencies();
  await getIt.unregister<LoadHomeUseCase>();
  getIt.registerSingleton<LoadHomeUseCase>(_Home());
  await getIt.unregister<HomeViewModel>();
  final reads = getIt<HomeReadSession>().reads;
  getIt.registerFactoryParam<HomeViewModel, HomeInitialParams, dynamic>(
    (p, _) => HomeViewModel(getIt(param1: p), getIt(), reads, _Progress()),
  );
  getIt<AgentSession>().select('fixture');
  addTearDown(() async {
    reads.close();
    router.dispose();
    await getIt.reset();
  });
  router.go(HomeRoute.path);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  Future<void> tap(String label) async {
    final target = find.text(label).first;
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    }
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> back() async {
    router.pop();
    await tester.pumpAndSettle();
  }

  Future<void> run(String name, Future<void> Function() action) async {
    if (measure != null) {
      await measure(name, action);
    } else {
      await action();
    }
  }

  await run('first_open', () => tap('AI agents'));
  expect(find.text('ChatGPT'), findsOneWidget);
  expect(find.text('Grok'), findsOneWidget);
  await tap('Claude');
  expect(find.text('NO PROGRAMS YET'), findsOneWidget);
  await tap('NEW PROGRAM WITH CLAUDE');
  await tap('Mobility');
  expect(find.textContaining('Claude, use welaiq-mcp'), findsOneWidget);
  expect(find.textContaining('mobility,'), findsOneWidget);
  await back();
  await back();
  await tap('Gemini');
  expect(find.textContaining('existing account'), findsOneWidget);
  clients.add('gemini');
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
  expect(find.text('GEMINI'), findsOneWidget);
  expect(find.text('NO PROGRAMS YET'), findsOneWidget);
  await back();
  await tap('ChatGPT');
  expect(requests.where((r) => r.path.endsWith('/draft')), isEmpty);
  Future<void> scroll() async {
    for (final dy in [-450.0, 450.0]) {
      await tester.timedDrag(find.byType(CustomScrollView).first, Offset(0, dy), const Duration(milliseconds: 650));
      await tester.pumpAndSettle();
    }
  }

  await scroll();
  await run('warm_scroll', scroll);
  await tap('STARTER');
  expect(find.text('Reduced load'), findsOneWidget);
  expect(find.text('min'), findsNothing);
  await tap('ASK CHATGPT FOR CHANGES');
  expect(find.textContaining('Starter” (ID: draft)'), findsOneWidget);
  await back();
  await tap('OPEN PROGRAM');
  expect(router.state.name, HomeRoute.name);
  expect(reads.selectedProgramId, 'draft');
  expect(requests.every((r) => r.method == 'GET'), isTrue);
  await tap('AI agents');
  await tap('Gemini');
  expect(find.text('NO PROGRAMS YET'), findsOneWidget);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}
