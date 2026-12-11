import 'package:fitai/features/onboarding/agent_setup/agent_setup_presentation_view_state.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class AgentSetupLayout extends StatelessWidget {
  const AgentSetupLayout({
    super.key,
    required this.connectionLink,
    required this.onCopy,
    required this.onOpen,
    required this.onBack,
    required this.assistant,
    required this.status,
  });
  final String? connectionLink;
  final VoidCallback onCopy, onBack, onOpen;
  final CoachAssistant assistant;
  final AgentSetupStatus status;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final label = assistant == CoachAssistant.other ? 'your AI agent' : assistant.label;
    final statusLabel = switch (status) {
      AgentSetupStatus.waitingForAgent => 'Waiting for $label to connect…',
      AgentSetupStatus.waitingForProgram => 'Waiting for your training program…',
    };
    final firstInstruction = switch (assistant) {
      CoachAssistant.chatGpt => 'Settings → Connectors → Add',
      CoachAssistant.claude => 'Add a custom connector in your settings',
      CoachAssistant.gemini || CoachAssistant.other => 'Open the MCP connection settings in your client',
    };
    final steps = [
      ('Open $label', firstInstruction),
      ('Paste the link', 'WELAIQ appears in your tools'),
      ('Say “Build my WELAIQ program”', 'Answer a few questions — about 3 min'),
    ];
    return CoachStepLayout(
      onBack: onBack,
      step: 'Step 2 of 3 · $label',
      title: 'Add WELAIQ to $label',
      action: assistant == CoachAssistant.other ? 'Share connection link' : 'Open $label',
      onAction: onOpen,
      content: [
        CoachPanel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text('YOUR CONNECTION LINK', style: theme.type.overline.secondary),
                Text(connectionLink ?? '—', style: theme.type.body.main),
                UiKitButton(
                  label: 'Copy link',
                  onPressed: connectionLink?.isNotEmpty == true ? onCopy : null,
                  variant: UiKitButtonVariant.secondary,
                  blur: false,
                ),
              ],
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('THEN', style: theme.type.overline.secondary),
            const SizedBox(height: 12),
            for (final (index, (title, detail)) in steps.indexed) ...[
              if (index > 0) const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  CoachStepBadge(index + 1),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(title, style: theme.type.body.main),
                        Text(detail, style: theme.type.caption.secondary),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.only(left: 10, right: 12, top: 6, bottom: 6),
            decoration: BoxDecoration(
              color: theme.colors.bgControl,
              border: Border.all(color: theme.colors.borderMain),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Assets.uikit.connectionStatusDot.svg(
                  excludeFromSemantics: true,
                  colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                ),
                Flexible(child: Text(statusLabel.toUpperCase(), style: theme.type.overline.main)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Connect ChatGPT', size: Size(393, 852))
Widget agentSetupPreview() => _preview(AgentSetupStatus.waitingForAgent);

@Preview(name: 'Waiting for training program', size: Size(393, 852))
Widget agentSetupWaitingForProgramPreview() => _preview(AgentSetupStatus.waitingForProgram);

Widget _preview(AgentSetupStatus status) => MaterialApp(
  home: AgentSetupLayout(
    assistant: CoachAssistant.chatGpt,
    status: status,
    connectionLink: 'mcp.welaiq.app/u/mk-7f3a9c',
    onCopy: () {},
    onOpen: () {},
    onBack: () {},
  ),
);
