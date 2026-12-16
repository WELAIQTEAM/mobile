import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_layout.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_layout.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_layout.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';

const agentScenes = {
  'ai_agents': 'AiAgentsPage',
  'agent_programs': 'AgentProgramsPage',
  'agent_empty': 'AgentProgramsPage',
  'agent_program': 'AgentProgramPage',
};
const original =
    'I want to get stronger and leaner. 3 days a week at the gym, about 50 minutes each. I’m a beginner with weights. Focus on glutes and legs, but keep the upper body too. My left knee gets sore with deep squats — please go easy on those at first.';
final strength = TrainingProgram(
  id: 'strength',
  title: 'Full body strength',
  status: 'active',
  startDate: null,
  durationWeeks: 12,
  phases: const [],
  counts: (total: 0, finished: 0),
  weekdays: const [1, 3, 5],
  createdBy: 'chatgpt',
  createdAt: DateTime(2026, 10, 12, 21, 4),
  currentWeek: 3,
  averagePlannedDurationMinutes: 50,
  originalPrompt: original,
  originalPromptPreview: original.substring(0, 200),
  changes: [
    (
      createdAt: DateTime(2026, 11, 2),
      provider: 'chatgpt',
      prompt: 'My knee feels a bit off, go easier on squats this week.',
      summary: 'Lighter squats for one week',
    ),
  ],
);
final starter = TrainingProgram(
  id: 'starter',
  title: '4-week starter',
  status: 'draft',
  startDate: null,
  durationWeeks: 4,
  phases: const [],
  counts: (total: 0, finished: 0),
  weekdays: const [2, 4],
  createdBy: 'chatgpt',
  createdAt: DateTime(2026, 9),
  originalPromptPreview: 'I’m new to strength training. Something easy at home, 30 minutes, twice a week.',
);

class AgentScene extends StatelessWidget {
  const AgentScene(this.scene, {super.key, this.onSelect});
  final String scene;
  final ValueChanged<CoachAssistant>? onSelect;
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: EdgeInsets.only(top: 44, bottom: scene == 'ai_agents' || scene == 'ai_agents_empty' ? 15 : 34),
    ),
    child: switch (scene) {
      'ai_agents' || 'ai_agents_empty' => Scaffold(
        extendBody: true,
        bottomNavigationBar: UiKitBottomNavigation(
          destinations: MainNavigationShell.destinations,
          selectedIndex: 2,
          onSelected: (_) {},
        ),
        body: AiAgentsLayout(
          agents: scene == 'ai_agents_empty'
              ? const {}
              : const {CoachAssistant.chatGpt: (total: 2, active: 1), CoachAssistant.claude: (total: 0, active: 0)},
          onSelect: onSelect ?? (_) {},
        ),
      ),
      'agent_program' => AgentProgramLayout(program: strength, onBack: () {}, onAsk: () {}, onWorkout: () {}),
      _ => AgentProgramsLayout(
        assistant: scene == 'agent_empty' ? CoachAssistant.claude : CoachAssistant.chatGpt,
        programs: scene == 'agent_empty' ? [] : [strength, starter],
        onBack: () {},
        onCreate: () {},
        onOpen: (_) {},
      ),
    },
  );
}
