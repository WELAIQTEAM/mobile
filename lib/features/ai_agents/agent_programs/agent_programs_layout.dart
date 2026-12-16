import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/features/onboarding/widgets/coach_step_layout.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/ai_agents/presentation/agent_widgets.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';

class AgentProgramsLayout extends StatelessWidget {
  const AgentProgramsLayout({
    super.key,
    required this.assistant,
    required this.programs,
    required this.onBack,
    required this.onCreate,
    required this.onOpen,
  });
  final CoachAssistant assistant;
  final List<TrainingProgram>? programs;
  final VoidCallback onBack, onCreate;
  final ValueChanged<TrainingProgram> onOpen;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final t = theme.type;
    final label = assistant == CoachAssistant.other ? 'your AI agent' : assistant.label;
    final items = programs;
    return AgentScaffold(
      title: assistant.label,
      caption: 'Connected agent',
      back: onBack,
      primary: 'New program with $label',
      secondary: 'Disconnect $label',
      onPrimary: onCreate,
      body: (insets) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: insets.copyWith(bottom: 0),
            sliver: const SliverToBoxAdapter(
              child: Align(alignment: Alignment.centerLeft, child: AgentStatus('Connected')),
            ),
          ),
          if (items != null && items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: insets.bottom + 20),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: theme.colors.bgControl, shape: BoxShape.circle),
                        child: Assets.uikit.iconAiCoach.svg(
                          width: 28,
                          height: 28,
                          colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('NO PROGRAMS YET', style: t.h4.main),
                      const SizedBox(height: 8),
                      Text(
                        'Programs $label makes for you\nwill show up here.',
                        textAlign: TextAlign.center,
                        style: t.bodySmall.secondary,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (items != null) ...[
            SliverPadding(
              padding: insets.copyWith(top: 24, bottom: 8),
              sliver: SliverToBoxAdapter(child: Text('PROGRAMS', style: t.overline.secondary)),
            ),
            SliverPadding(
              padding: insets.copyWith(top: 0),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _ProgramCard(items[i], onOpen),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard(this.p, this.open);
  final TrainingProgram p;
  final ValueChanged<TrainingProgram> open;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final t = theme.type;
    return CoachPanel(
      ink: true,
      child: InkWell(
        onTap: () => open(p),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(p.title.toUpperCase(), style: t.h4.main)),
                  AgentStatus(p.status, active: p.status == 'active'),
                  Assets.uikit.iconWorkoutChevron.svg(
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                [
                  '${p.durationWeeks} weeks',
                  if (p.weekdays.isNotEmpty) '${p.weekdays.length}× per week',
                  if (p.createdAt case final date?) 'since ${agentDate(date)}',
                ].join(' · '),
                style: t.bodySmall.secondary,
              ),
              if (p.originalPromptPreview case final prompt?) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(width: 2, color: theme.colors.bgAccent)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text('“$prompt”', maxLines: 3, overflow: TextOverflow.ellipsis, style: t.bodySmall.main),
                      Text(
                        ['Your prompt', if (p.createdAt case final date?) agentDate(date)].join(' · '),
                        style: t.caption.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
