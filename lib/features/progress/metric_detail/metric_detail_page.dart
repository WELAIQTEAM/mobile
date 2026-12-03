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
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: progressDetailAppBar(context, measure.title, onBack),
      bodyBuilder: (_, insets) => ListView(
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
              _MuscleGroup(title: 'BY MUSCLE · ${data.range.toUpperCase()}', rows: data.byVolume, volume: true),
            if (volume && data.byVolume.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Text('No muscle volume recorded this week.', style: t.type.bodySmall.secondary),
              ),
            if (!volume && data.trained.isNotEmpty)
              _MuscleGroup(title: 'TRAINED · ${data.trained.length}', rows: data.trained),
            if (!volume && data.untrained.isNotEmpty)
              _MuscleGroup(title: 'NOT STARTED YET · ${data.untrained.length}', rows: data.untrained),
            const SizedBox(height: 36),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(Icons.auto_awesome_outlined, color: t.colors.textAccent, size: 20),
                Expanded(
                  child: Text(
                    volume
                        ? 'Volume = weight × reps across all sets.\nBodyweight moves count as 0 kg.'
                        : ['Targets come from your plan.', if (data.nextWorkout != null) data.nextWorkout!].join(' '),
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
    );
  }
}

class _MuscleGroup extends StatelessWidget {
  const _MuscleGroup({required this.title, required this.rows, this.volume = false});
  final String title;
  final List<MuscleTotal> rows;
  final bool volume;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(title, style: t.type.overline.secondary),
          WeekCard(
            child: Column(
              spacing: 16,
              children: [
                for (final m in rows)
                  Column(
                    spacing: 8,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(m.name, style: t.type.body.main),
                                if (!volume && m.target > 0 && m.sets >= m.target)
                                  Container(
                                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: t.colors.bgAccentSubtle,
                                      border: Border.all(color: t.colors.borderAccent),
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    child: Text('● DONE', style: t.type.overline.accent),
                                  ),
                              ],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              style: t.type.bodySmall.secondary,
                              children: [
                                TextSpan(
                                  text: volume ? journalMetricNumber(m.volume) : '${m.sets}',
                                  style: m.sets == 0 && !volume
                                      ? t.type.bodySmall.secondary
                                      : m.sets >= m.target && m.target > 0 && !volume
                                      ? t.type.bodySmall.accent
                                      : t.type.bodySmall.main,
                                ),
                                TextSpan(
                                  text: volume
                                      ? ' kg'
                                      : m.target > 0
                                      ? ' / ${m.target} sets'
                                      : ' sets',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      LinearProgressIndicator(
                        value: volume
                            ? m.volume / rows.first.volume
                            : m.target == 0
                            ? 0
                            : (m.sets / m.target).clamp(0, 1),
                        minHeight: 6,
                        color: t.colors.bgAccent,
                        backgroundColor: t.colors.bgControl,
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
