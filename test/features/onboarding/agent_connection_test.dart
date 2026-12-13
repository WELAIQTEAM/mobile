import 'package:fitai/features/home/domain/model/failures/check_active_program_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/get_access_token_failure.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/data/auth_interceptor.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_navigator.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_view_model.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_navigator.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_presentation_view_state.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_view_model.dart';
import 'package:fitai/features/onboarding/data/connected_agents_repository.dart';
import 'package:fitai/features/onboarding/domain/model/connected_agent.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/splash/splash_navigator.dart';
import 'package:fitai/router.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter_test/flutter_test.dart';

class _Auth extends Fake implements AuthRepository {
  @override
  Future<Either<GetAccessTokenFailure, String?>> getAccessToken() async => right('test-token');
}

class _Navigator extends Fake implements CoachSelectionNavigator, AgentSetupNavigator {
  final actions = <String>[];
  @override
  Future<bool> openAssistant(CoachAssistant assistant, String prompt) async {
    actions.add('open:${assistant.provider}:$prompt');
    return true;
  }

  @override
  void instructions(CoachAssistant assistant) => actions.add('setup:${assistant.provider}');
  @override
  void openHome() => actions.add('home');
  @override
  void signIn() => actions.add('signIn');
  @override
  void back() => actions.add('back');
}

ConnectedAgentsResult agents([String? provider]) => right({
  if (provider != null)
    'client': ConnectedAgent(clientId: 'client', provider: provider, lastSeenAt: DateTime.utc(2020)),
});
final timeout = Left<LoadConnectedAgentsFailure, Map<String, ConnectedAgent>>(
  const LoadConnectedAgentsFailure.unknown(ApiError(type: ApiErrorType.timeout)),
);

void main() {
  late List<Completer<ConnectedAgentsResult>> requests;
  late List<Completer<Either<CheckActiveProgramFailure, bool>>> programRequests;
  late AgentSession session;
  late _Navigator navigator;
  setUp(() {
    requests = [];
    programRequests = [];
    session = AgentSession(
      LoadConnectedAgentsUseCase(() {
        final request = Completer<ConnectedAgentsResult>();
        requests.add(request);
        return request.future;
      }),
    )..select('alice');
    navigator = _Navigator();
  });

  AgentSetupViewModel setup(CoachAssistant assistant) => AgentSetupViewModel(
    AgentSetupPresentationViewState(assistant),
    navigator,
    session,
    () {
      final request = Completer<Either<CheckActiveProgramFailure, bool>>();
      programRequests.add(request);
      return request.future;
    },
  )..setVisible(true);

  CoachSelectionViewModel selection() => CoachSelectionViewModel(
    const CoachSelectionPresentationViewState(),
    navigator,
    session,
  )..setVisible(true);

  test('API uses mobile bearer auth and indexes records by OAuth client ID', () async {
    final body = <String, dynamic>{
      'agents': [
        {'clientId': 'oauth-metadata', 'provider': 'chatgpt', 'lastSeenAt': '2020-03-01T00:00:00Z'},
      ],
    };
    int status = 200;
    final repo = ConnectedAgentsRepository(
      DioService(
        client: Dio(),
        interceptors: [
          AuthInterceptor(authRepository: _Auth()),
          InterceptorsWrapper(
            onRequest: (request, handler) {
              expect(request.path, '/api/v1/me/agents');
              expect(request.method, 'GET');
              expect(request.headers['Authorization'], 'Bearer test-token');
              handler.resolve(Response(requestOptions: request, data: body, statusCode: status));
            },
          ),
        ],
      ),
    );
    final records = (await repo.load()).getSuccess()!;
    expect(records.keys, ['oauth-metadata']);
    expect(records.values.single.lastSeenAt, DateTime.utc(2020, 3));
    body['agents'] = [
      {'client_id': 'production-client', 'provider': 'chatgpt', 'last_seen_at': '2020-03-01T00:00:00Z'},
    ];
    final production = (await repo.load()).getSuccess()!;
    expect(production['production-client']!.provider, 'chatgpt');
    expect(production['production-client']!.lastSeenAt, DateTime.utc(2020, 3));
    for (final provider in ['cursor', 'grok']) {
      body['agents'] = [
        {'client_id': 'grok-id', 'provider': provider, 'last_seen_at': '2020-03-01T00:00:00Z'},
      ];
      expect((await repo.load()).getSuccess()!['grok-id']!.provider, CoachAssistant.grok.provider);
    }
    body['agents'] = [];
    expect((await repo.load()).getSuccess(), isEmpty);
    body['agents'] = [
      {'provider': 'other'},
    ];
    expect((await repo.load()).getFailure()!.error.type, ApiErrorType.invalidResponse);
    status = 401;
    expect((await repo.load()).getFailure()!.type, LoadConnectedAgentsFailureType.unauthenticated);
  });

  testWidgets('The signed-in routes open Connect and a covered setup page stops polling', (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    final app = AppNavigator(router);
    getIt.pushNewScope();
    addTearDown(getIt.popScope);
    getIt.registerSingleton<AppNavigator>(app);
    onboarding.configureDependencies();
    getIt.pushNewScope();
    addTearDown(getIt.popScope);
    getIt.registerSingleton<AgentSession>(session);

    SplashNavigator(app).openOnboarding(subject: 'alice');
    expect(router.routeInformationProvider.value.uri.path, CoachSelectionRoute.path);
    FirstOpenNavigator(app).openOnboarding(subject: 'alice');
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    requests.single.complete(agents('chatgpt'));
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grok'));
    await tester.pumpAndSettle();
    expect(find.text('ADD WELAIQ TO GROK'), findsOneWidget);
    expect(requests, hasLength(2));
    requests.last.complete(agents());
    await tester.pump();
    final dialog = showDialog<void>(
      context: tester.element(find.text('OPEN GROK')),
      builder: (_) => const AlertDialog(content: Text('cover')),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    expect(requests, hasLength(2));
    Navigator.of(tester.element(find.text('cover'))).pop();
    await dialog;
    await tester.pumpAndSettle();
    expect(requests, hasLength(3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    requests.last.complete(agents('grok'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('ADD WELAIQ TO GROK'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(requests, hasLength(4));
    router.pop();
    await tester.pumpAndSettle();
    requests.last.complete(agents('grok'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Grok'), findsOneWidget);
    expect(requests, hasLength(4));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Other assistants receive the full setup prompt for sharing', (tester) async {
    final vm = setup(CoachAssistant.other);
    await vm.openAssistant();
    expect(navigator.actions, ['open:other:$agentSetupPrompt']);
    await vm.close();
  });

  testWidgets('Grok waits for its own connection before checking programs', (tester) async {
    final vm = setup(CoachAssistant.grok);
    await tester.pump();
    requests.single.complete(agents('other'));
    await tester.pump();
    expect(vm.state.status, AgentSetupStatus.waitingForAgent);
    expect(programRequests, isEmpty);
    await tester.pump(const Duration(seconds: 15));
    requests.last.complete(agents('grok'));
    await tester.pump();
    expect(vm.state.status, AgentSetupStatus.waitingForProgram);
    programRequests.single.complete(right(true));
    await tester.pump();
    expect(navigator.actions, ['home']);
    await vm.close();
  });

  for (final match in [true, false]) {
    testWidgets('Connect waits for the initial response and checks only the selected provider (match=$match)', (
      tester,
    ) async {
      final vm = selection();
      await tester.pump();
      vm.connect(CoachAssistant.chatGpt);
      vm.connect(CoachAssistant.chatGpt);
      requests.single.complete(agents(match ? 'chatgpt' : 'claude'));
      await tester.pump();
      expect(navigator.actions, ['setup:chatgpt']);
      await vm.close();
    });
  }

  testWidgets('A timeout preserves the snapshot, a successful empty response replaces it, logout clears it', (
    tester,
  ) async {
    for (final result in [agents('claude'), timeout, agents(), agents('chatgpt')]) {
      final read = session.refresh(() => true);
      await tester.pump();
      requests.last.complete(result);
      await read;
      if (result == timeout) expect(session.hasProvider('claude'), isTrue);
      if (result.getSuccess()?.isEmpty == true) expect(session.hasProvider('claude'), isFalse);
    }
    session.select('bob');
    expect(session.hasProvider('chatgpt'), isFalse);
  });

  testWidgets('Setup retries after completion with jitter and accepts any matching other client once', (tester) async {
    final vm = setup(CoachAssistant.other);
    await tester.pump();
    await tester.pump(const Duration(seconds: 15));
    expect(requests, hasLength(1));
    for (final result in [timeout, agents(), agents('claude')]) {
      final count = requests.length;
      requests.last.complete(result);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 6999));
      expect(requests, hasLength(count));
      await tester.pump(const Duration(milliseconds: 6001));
      expect(requests, hasLength(count + 1));
      expect(navigator.actions, isEmpty);
    }
    requests.last.complete(agents('other'));
    await tester.pump();
    expect(vm.state.status, AgentSetupStatus.waitingForProgram);
    expect(programRequests, hasLength(1));
    for (final response in <Either<CheckActiveProgramFailure, bool>>[
      left(const CheckActiveProgramFailure.unknown(ApiError(type: ApiErrorType.network))),
      right(false),
    ]) {
      final count = programRequests.length;
      programRequests.last.complete(response);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 6999));
      expect(programRequests, hasLength(count));
      await tester.pump(const Duration(milliseconds: 6001));
      expect(programRequests, hasLength(count + 1));
      expect(navigator.actions, isEmpty);
    }
    programRequests.last.complete(right(true));
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(navigator.actions, ['home']);
    expect(requests, hasLength(4));
    await vm.close();
  });

  testWidgets('An already connected provider starts at programs and ignores a response after leaving', (tester) async {
    final initial = session.refresh(() => true);
    await tester.pump();
    requests.single.complete(agents('claude'));
    await initial;
    final vm = setup(CoachAssistant.claude);
    expect(vm.state.status, AgentSetupStatus.waitingForProgram);
    vm.back();
    programRequests.single.complete(right(true));
    await tester.pump(const Duration(seconds: 15));
    expect(requests, hasLength(1));
    expect(navigator.actions, ['back']);
    await vm.close();
  });

  testWidgets('Resume drains the old request and checks immediately without parallel GETs', (tester) async {
    final vm = setup(CoachAssistant.chatGpt);
    await tester.pump();
    vm.setVisible(false);
    await tester.pump(const Duration(seconds: 30));
    vm.setVisible(true);
    await tester.pump();
    expect(requests, hasLength(1));
    requests.first.complete(agents('chatgpt'));
    await tester.pump();
    expect(requests, hasLength(2));
    expect(navigator.actions, isEmpty);
    requests.last.complete(agents('chatgpt'));
    await tester.pump();
    expect(vm.state.status, AgentSetupStatus.waitingForProgram);
    programRequests.single.complete(right(true));
    await tester.pump();
    expect(navigator.actions, ['home']);
    await vm.close();
  });

  for (final event in ['back', 'account', 'close', 'provider', '401']) {
    testWidgets('Pending response after $event', (tester) async {
      final first = event == 'provider' ? selection() : null;
      final second = first == null ? setup(CoachAssistant.chatGpt) : null;
      await tester.pump();
      first?.connect(CoachAssistant.chatGpt);
      switch (event) {
        case 'back':
          second!.back();
        case 'account':
          session.select('bob');
          session.select('alice');
        case 'close':
          await second!.close();
        case 'provider':
          first!.connect(CoachAssistant.claude);
      }
      requests.single.complete(
        event == '401'
            ? left(
                const LoadConnectedAgentsFailure.unauthenticated(
                  ApiError(type: ApiErrorType.response, statusCode: 401),
                ),
              )
            : agents('chatgpt'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 15));
      expect(requests, hasLength(1));
      expect(navigator.actions, switch (event) {
        'back' => ['back'],
        '401' => ['signIn'],
        'provider' => ['setup:claude'],
        _ => <String>[],
      });
      await first?.close();
      if (event != 'close') await second?.close();
    });
  }
}
