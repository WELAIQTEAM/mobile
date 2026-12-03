import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'dart:math' as math;
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/progress/progress_panel.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

UiKitAppBar progressDetailAppBar(BuildContext context, String title, VoidCallback onBack) {
  final t = UiKitTheme.of(context);
  return UiKitAppBar(
    onBack: onBack,
    backgroundColor: t.colors.bgMain,
    leadingWidth: 72,
    titleSpacing: 0,
    toolbarHeight: 28 + MediaQuery.textScalerOf(context).scale(46),
    backButton: UiKitGradientSurface(
      blur: false,
      child: IconButton(
        tooltip: 'Back',
        onPressed: onBack,
        style: IconButton.styleFrom(fixedSize: const Size.square(44), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        icon: Assets.uikit.chevronRight.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
        ),
      ),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('PROGRESS', style: t.type.overline.accent),
        Text(title, style: t.type.h2.main),
      ],
    ),
  );
}

class WeekSwitcher extends StatelessWidget {
  const WeekSwitcher({super.key, required this.week, required this.onChange, this.height = 46});
  final ProgressWeek week;
  final ValueChanged<int> onChange;
  final double height;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), current = progressMonday(week.today);
    final prefix = week.start == current
        ? 'This week'
        : week.start == progressDay(current, -7)
        ? 'Last week'
        : 'Week';
    final arrows = IconButton.styleFrom(
      foregroundColor: t.colors.textMain,
      disabledForegroundColor: t.colors.textDisabled,
      minimumSize: Size.square(height),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return UiKitGradientSurface(
      blur: false,
      child: Row(
        children: [
          IconButton(
            style: arrows,
            tooltip: 'Previous week',
            onPressed: () => onChange(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text('$prefix · ${week.range}', textAlign: TextAlign.center, style: t.type.body.main),
          ),
          IconButton(
            style: arrows,
            tooltip: 'Next week',
            onPressed: week.start.isBefore(current) ? () => onChange(1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ProgressPanel(
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(17), child: child),
    ),
  );
}

class WeekCardTitle extends StatelessWidget {
  const WeekCardTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: t.type.h4.main),
              if (subtitle != null) Text(subtitle!, style: t.type.caption.secondary),
            ],
          ),
        ),
        Assets.uikit.iconWorkoutChevron.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
        ),
      ],
    );
  }
}

class WeekMetricCard extends StatelessWidget {
  const WeekMetricCard({super.key, required this.week, required this.measure, this.onTap});
  final ProgressWeek week;
  final ProgressMeasure measure;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final compact = onTap != null, t = UiKitTheme.of(context), volume = measure == ProgressMeasure.volume;
    final values = volume ? week.dailyVolume : week.dailySets;
    final peak = values.fold<num>(0, math.max), total = volume ? week.volume : week.sets;
    final prior = volume ? week.previousVolume : week.previousSets;
    final diff = volume ? (prior == 0 ? null : 100 * (total - prior) / prior) : total - prior;
    final highlight = values.lastIndexWhere((n) => n > 0);
    final current = week.start == progressMonday(week.today);
    return WeekCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: compact ? 12 : 4,
        children: [
          if (compact)
            WeekCardTitle(measure.title)
          else
            Text(
              '${volume ? 'Volume' : 'Sets'} ${current ? 'this week' : 'during week'}',
              style: t.type.bodySmall.secondary,
            ),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text.rich(
                TextSpan(
                  text: journalMetricNumber(total),
                  style: compact ? t.type.h2.main : t.type.h4.main,
                  children: [
                    if (volume || !compact)
                      TextSpan(
                        text: volume ? (compact ? ' kg' : ' KG') : ' SETS',
                        style: compact ? t.type.caption.secondary : t.type.h4.main,
                      ),
                  ],
                ),
              ),
              if (!compact && diff != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (diff != 0)
                      RotatedBox(
                        quarterTurns: diff < 0 ? 1 : 3,
                        child: Assets.uikit.playTriangle.svg(
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
                        ),
                      ),
                    Text(
                      '${volume ? diff.abs().round() : journalMetricNumber(diff.abs())}${volume ? '%' : ''} vs last week',
                      style: t.type.bodySmall.accent,
                    ),
                  ],
                ),
            ],
          ),
          if (!compact) const SizedBox(height: 78),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Flexible(
                  child: Semantics(
                    label: '${progressDays[i]}: ${journalMetricNumber(values[i])} ${volume ? 'kg' : 'sets'}',
                    excludeSemantics: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: compact ? 4 : 8,
                      children: [
                        Container(
                          width: compact ? 10 : 24,
                          height: peak == 0 ? 4 : math.max(4.0, values[i] / peak * (compact ? 36 : 96)),
                          decoration: BoxDecoration(
                            color: values[i] > 0 && (compact || i == highlight)
                                ? t.colors.bgAccent
                                : t.colors.bgControl,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        Text(
                          compact ? progressDays[i][0] : '${progressDay(week.start, i).day}\n${progressDays[i]}',
                          textAlign: TextAlign.center,
                          style: compact ? t.type.finePrint.secondary : t.type.caption.secondary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
