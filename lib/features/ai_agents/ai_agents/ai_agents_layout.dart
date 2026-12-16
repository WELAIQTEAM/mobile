import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/ai_agents/presentation/agent_widgets.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_layout.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_presentation_view_state.dart';

class AiAgentsLayout extends StatelessWidget {
  const AiAgentsLayout({super.key, required this.agents, required this.onSelect});
  final Map<CoachAssistant, AgentCount>? agents;
  final ValueChanged<CoachAssistant> onSelect;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final type = theme.type;
    final data = agents;
    return AgentScaffold(
      body: (insets) => ListView(
        padding: insets,
        children: [
          Text('YOUR COACHES', style: type.overline.accent),
          const SizedBox(height: 8),
          Text('AI AGENTS', style: type.reorderTitle.main),
          if (data != null)
            for (final connected in [true, false])
              if (data.isNotEmpty && connected || !connected && data.length < CoachAssistant.values.length) ...[
                SizedBox(height: connected || data.isEmpty ? 30 : 24),
                Text(
                  data.isEmpty
                      ? 'CHOOSE YOUR ASSISTANT'
                      : connected
                      ? 'CONNECTED'
                      : 'NOT CONNECTED',
                  style: type.overline.secondary,
                ),
                const SizedBox(height: 8),
                CoachPanel(
                  ink: true,
                  child: Column(
                    children: [
                      for (final a in CoachAssistant.values)
                        if (data.containsKey(a) == connected) ...[
                          if (!connected && a != CoachAssistant.values.firstWhere((x) => !data.containsKey(x)))
                            Divider(height: 1, color: theme.colors.borderMain),
                          AssistantRow(
                            assistant: a,
                            connected: connected,
                            onConnect: () => onSelect(a),
                            subtitle: connected
                                ? _count(context, data[a]!)
                                : data.isEmpty || a == CoachAssistant.other
                                ? null
                                : Text('Connect to use as your coach', style: type.caption.secondary),
                          ),
                        ],
                    ],
                  ),
                ),
              ],
        ],
      ),
    );
  }

  Widget _count(BuildContext context, AgentCount count) {
    final t = UiKitTheme.of(context).type.caption;
    return Text.rich(
      TextSpan(
        children: [
          if (count.active > 0) ...[
            TextSpan(text: '${count.active} active', style: t.accent),
            const TextSpan(text: ' · '),
          ],
          TextSpan(
            text: switch (count.total) {
              null => 'Connected',
              0 => 'No programs yet',
              1 => '1 program',
              _ => '${count.total} programs',
            },
          ),
        ],
      ),
      style: t.secondary,
    );
  }
}
