import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/ai_agents/presentation/agent_widgets.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';

String? _label(String? provider) => CoachAssistant.values.where((a) => a.provider == provider).firstOrNull?.label;

class AgentProgramLayout extends StatelessWidget {
  const AgentProgramLayout({
    super.key,
    required this.program,
    required this.onBack,
    required this.onWorkout,
    required this.onAsk,
  });
  final TrainingProgram? program;
  final VoidCallback onBack, onWorkout, onAsk;
  @override
  Widget build(BuildContext context) {
    final p = program;
    final t = UiKitTheme.of(context).type;
    final agent = _label(p?.createdBy);
    if (p == null || agent == null) {
      return AgentScaffold(title: 'Program', caption: 'AI agents', back: onBack, body: (_) => const SizedBox.shrink());
    }
    final stats = [
      ('${p.durationWeeks}', 'weeks'),
      if (p.weekdays.isNotEmpty) ('${p.weekdays.length}×', 'per week'),
      if (p.averagePlannedDurationMinutes case final minutes?) ('$minutes', 'min'),
    ];
    return AgentScaffold(
      title: p.title,
      caption: [agent, if (p.createdAt case final date?) 'since ${agentDate(date)}'].join(' · '),
      back: onBack,
      primary: 'Open program',
      secondary: 'Ask ${p.createdBy == 'other' ? 'your AI agent' : agent} for changes',
      onPrimary: onWorkout,
      onSecondary: onAsk,
      body: (insets) => ListView(
        padding: insets,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AgentStatus(
              [
                p.status,
                if (p.status == 'active' && p.currentWeek != null) 'Week ${p.currentWeek} of ${p.durationWeeks}',
              ].join(' · '),
              active: p.status == 'active',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (index, stat) in stats.indexed) ...[
                if (index > 0)
                  SizedBox(
                    height: 45,
                    child: VerticalDivider(width: 1, color: UiKitTheme.of(context).colors.borderMain),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Text(stat.$1, style: t.h2.main),
                      Text(stat.$2, style: t.finePrint.secondary),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (p.originalPrompt case final prompt?) ...[
            const SizedBox(height: 32),
            Text('YOUR PROMPT', style: t.overline.secondary),
            const SizedBox(height: 8),
            CoachPanel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text('“$prompt”', style: t.body.main),
                    Text(
                      ['Sent to $agent', if (p.createdAt case final date?) agentDate(date, time: true)].join(' · '),
                      style: t.caption.secondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (p.changes.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text('LATER CHANGES · ${p.changes.length}', style: t.overline.secondary),
            for (final change in p.changes) ...[
              const SizedBox(height: 8),
              CoachPanel(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      if (change.createdAt != null || change.provider != null)
                        Text(
                          [
                            if (change.createdAt case final date?) agentDate(date),
                            if (change.provider case final provider?) _label(provider) ?? provider,
                          ].join(' · ').toUpperCase(),
                          style: t.overline.accent,
                        ),
                      if (change.prompt case final prompt?) Text('“$prompt”', style: t.body.main),
                      if (change.summary case final summary?) Text(summary, style: t.bodySmall.secondary),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
