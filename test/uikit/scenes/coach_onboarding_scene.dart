import 'package:dartz/dartz.dart' show right;
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_page.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_page.dart';
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const coachSize = Size(393, 852);
const exampleLink = 'mcp.welaiq.app/u/mk-7f3a9c';

class _SceneNavigator extends Fake implements AppNavigator {}

class _SceneEndpoints extends Fake implements ApiEndpoints {
  @override
  String get mcpConnectionLink => exampleLink;
}

void configureCoachScene() {
  getIt.pushNewScope();
  addTearDown(getIt.popScope);
  getIt.registerSingleton<AppNavigator>(_SceneNavigator());
  onboarding.configureDependencies();
  getIt.pushNewScope();
  addTearDown(getIt.popScope);
  getIt.registerSingleton<ApiEndpoints>(_SceneEndpoints());
  getIt.registerSingleton<AgentSession>(
    AgentSession(LoadConnectedAgentsUseCase(() async => right({})))..select('fixture'),
  );
}

Widget coachScene(Widget page) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
    child: page,
  ),
);
Widget coachSelectionScene() => coachScene(const CoachSelectionPage(initialParams: CoachSelectionInitialParams()));
Widget agentSetupScene() =>
    coachScene(const AgentSetupPage(initialParams: AgentSetupInitialParams(assistant: CoachAssistant.chatGpt)));
