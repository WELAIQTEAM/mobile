import 'package:fitai/features/progress/progress/progress_muscle_card.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_view_model.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class MetricDetailPage extends StatefulWidget with HasInitialParams {
  const MetricDetailPage({super.key, required this.initialParams});
  @override
  final MetricDetailInitialParams initialParams;
  @override
  State<MetricDetailPage> createState() => _MetricDetailPageState();
}

class _MetricDetailPageState extends State<MetricDetailPage>
    with ViewModelStateMixinAuto<MetricDetailViewState, MetricDetailViewModel, MetricDetailPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, s) => MetricDetailLayout(
      measure: s.measure,
      week: s.week,
      onBack: viewModel.navigateBack,
      onChange: viewModel.changeWeek,
      onRetry: () => viewModel.changeWeek(0),
    ),
  );
}

class MetricDetailLayout extends StatelessWidget {
  const MetricDetailLayout({
    super.key,
    required this.measure,
    required this.week,
    required this.onBack,
    required this.onChange,
    required this.onRetry,
  });
  final ProgressMeasure measure;
  final ProgressWeek? week;
  final VoidCallback onBack, onRetry;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), data = week;
    final volume = measure == ProgressMeasure.volume;
    final gap = measure == ProgressMeasure.muscles ? 32.0 : 24.0;
    final bar = progressDetailAppBar(context, measure.title, onBack, transparent: true);
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: PreferredSize(
        preferredSize: bar.preferredSize,
        child: ClipRect(
          child: Stack(fit: StackFit.expand, children: [const ProgressBackdrop(), bar]),
        ),
      ),
      bodyBuilder: (_, insets) => Stack(
        children: [
          const ProgressBackdrop(),
          ListView(
            padding: EdgeInsets.only(
              top: insets.top + 8,
              left: insets.left + 16,
              right: insets.right + 16,
              bottom: insets.bottom + 32,
            ),
            children: [
              if (data != null) ...[
                WeekSwitcher(week: data, onChange: onChange),
                const SizedBox(height: 16),
                if (measure == ProgressMeasure.muscles)
                  WeekCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text('${data.sets} SETS', style: t.type.h4.main),
                        Text(
                          '${data.trained.length} of ${data.muscles.length} muscles trained · ${data.atTarget} at target',
                          style: t.type.bodySmall.secondary,
                        ),
                      ],
                    ),
                  )
                else
                  WeekMetricCard(week: data, measure: measure),
                if (volume && data.byVolume.isNotEmpty)
                  _MuscleGroup(
                    title:
                        'BY MUSCLE · DONE / PLANNED ${data.start == progressMonday(data.today) ? 'THIS' : 'SELECTED'} WEEK',
                    rows: data.byVolume,
                    volume: true,
                    gap: gap,
                    start: data.start,
                  ),
                if (volume && data.byVolume.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Text('No muscle volume recorded this week.', style: t.type.bodySmall.secondary),
                  ),
                if (!volume && data.trained.isNotEmpty)
                  _MuscleGroup(
                    title: 'TRAINED · ${data.trained.length}',
                    rows: data.trained,
                    gap: gap,
                    start: data.start,
                  ),
                if (!volume && data.untrained.isNotEmpty)
                  _MuscleGroup(
                    title: 'NOT STARTED YET · ${data.untrained.length}',
                    rows: data.untrained,
                    gap: gap,
                    start: data.start,
                  ),
                SizedBox(height: gap + 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Assets.uikit.navigation.aiAgents.svg(
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
                    ),
                    Expanded(
                      child: Text(
                        volume
                            ? 'Planned = weight × reps of every set in this week’s plan. The bar fills as you train.'
                            : [
                                'Targets come from your plan.',
                                if (data.nextWorkout != null) data.nextWorkout!,
                              ].join(' '),
                        style: t.type.bodySmall.secondary,
                      ),
                    ),
                  ],
                ),
              ] else
                Align(
                  child: TextButton(onPressed: onRetry, child: const Text('Load week')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MuscleGroup extends StatelessWidget {
  const _MuscleGroup({
    required this.title,
    required this.rows,
    required this.gap,
    required this.start,
    this.volume = false,
  });
  final String title;
  final DateTime start;
  final double gap;
  final List<MuscleTotal> rows;
  final bool volume;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(title, style: t.type.overline.secondary),
          WeekCard(
            child: !volume
                ? ProgressMuscleGrid(muscles: rows, weekStart: start)
                : Column(
                    spacing: 16,
                    children: [
                      for (final m in rows)
                        Column(
                          spacing: 8,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(m.name, style: t.type.body.main)),
                                Text.rich(
                                  TextSpan(
                                    style: t.type.bodySmall.secondary,
                                    children: [
                                      TextSpan(text: journalMetricNumber(m.volume), style: t.type.bodySmall.main),
                                      TextSpan(
                                        text: m.plannedVolume > 0
                                            ? ' / ${journalMetricNumber(m.plannedVolume)} kg'
                                            : ' kg',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            LinearProgressIndicator(
                              value: m.plannedVolume > 0 ? (m.volume / m.plannedVolume).clamp(0, 1) : 0,
                              minHeight: 6,
                              color: t.colors.bgAccent,
                              backgroundColor: t.colors.bgControl,
                              stopIndicatorRadius: 0,
                              trackGap: 0,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
