import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

class WorkoutPage extends StatefulWidget with HasInitialParams {
  const WorkoutPage({super.key, required this.initialParams});

  @override
  final WorkoutInitialParams initialParams;

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage>
    with ViewModelStateMixinAuto<WorkoutViewState, WorkoutViewModel, WorkoutPage> {
  static const _muted = FitColors.muted;
  double? _sheetHeight;

  String _time(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  double _exerciseProgress(WorkoutViewState state, int index) {
    final exercise = state.exercises[index].planned;
    final sets = exercise.workingSets;
    if (sets.isEmpty) return 0;
    final plannedIds = sets.map((set) => set.id).toSet();
    final performedIds = <String>{};
    for (final execution in state.workout?.executions ?? []) {
      for (final set in execution.sets) {
        final id = set.plannedSetId;
        if (id != null && plannedIds.contains(id) && set.outcome == WorkoutSetOutcome.performed) {
          performedIds.add(id);
        }
      }
    }
    if (index == state.exerciseIndex && state.showsRecordedSet && state.setNumber <= sets.length) {
      performedIds.add(sets[state.setNumber - 1].id);
    }
    return performedIds.length / sets.length;
  }

  WorkoutSetExecution? _recorded(WorkoutViewState state, int index) {
    if (state.exercises.isEmpty) return null;
    final exercise = state.exercises[state.exerciseIndex].planned;
    final sets = exercise.workingSets;
    if (index >= sets.length) return null;
    for (final execution in (state.workout?.executions ?? []).reversed) {
      if (execution.plannedExerciseId != exercise.id) continue;
      for (final set in execution.sets.reversed) {
        if (set.plannedSetId == sets[index].id) return set;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: FitColors.background,
    body: stateObserver(builder: (context, state) {
      final resting = state.phase == WorkoutPhase.rest;
      return LayoutBuilder(builder: (context, constraints) {
        final expanded = constraints.maxHeight * .5;
        final collapsed = (constraints.maxHeight * .25).clamp(0.0, 220.0).clamp(0.0, expanded);
        return Stack(fit: StackFit.expand, children: [
          GestureDetector(
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() < 200) return;
              viewModel.selectExercise(state.exerciseIndex + (velocity < 0 ? 1 : -1));
            },
            child: ExerciseVideo(
              videoUrl: state.exerciseVideoUrl,
              imageUrl: state.exerciseImageUrl,
              autoplay: true,
              isPlaying: !resting,
              background: true,
            ),
          ),
          const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xBB0C0C10), Color(0x000C0C10), Color(0x660C0C10)],
              stops: [0, .45, 1]),
          ))),
          if (resting)
            Positioned.fill(bottom: collapsed, child: ColoredBox(
              color: const Color(0xB50C0C10),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Следующий подход через:', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 12),
                Text(_time(state.seconds), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                TextButton(onPressed: state.isBusy ? null : viewModel.startNextSet, child: const Text('Продолжить')),
              ])),
            )),
          Positioned(top: MediaQuery.paddingOf(context).top + 8, left: 20, right: 20,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton.filledTonal(onPressed: viewModel.navigateBack, icon: const Icon(Icons.close)),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: viewModel.openExerciseList,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  child: const Text('Все упражнения'),
                ),
              ]),
              const SizedBox(height: 18),
              Text(state.workout?.startedAt == null ? _time(state.seconds) : _time(DateTime.now().difference(state.workout!.startedAt!).inSeconds.clamp(0, 9999999))),
              const SizedBox(height: 8),
              Row(children: [for (var i = 0; i < state.exercises.length; i++) Expanded(child: Container(
                height: 8, margin: const EdgeInsets.only(right: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _exerciseProgress(state, i),
                    minHeight: 8,
                    backgroundColor: FitColors.surfaceSoft,
                    valueColor: const AlwaysStoppedAnimation<Color>(FitColors.primary),
                  ),
                ),
              ))]),
            ])),
          Align(alignment: Alignment.bottomCenter, child: GestureDetector(
            onVerticalDragStart: (_) => setState(() => _sheetHeight = state.isCollapsed ? collapsed : expanded),
            onVerticalDragUpdate: (details) => setState(() => _sheetHeight = ((_sheetHeight ?? collapsed) - details.delta.dy).clamp(collapsed, expanded)),
            onVerticalDragEnd: (details) {
              final open = (details.primaryVelocity ?? 0).abs() > 200
                  ? (details.primaryVelocity ?? 0) < 0
                  : (_sheetHeight ?? collapsed) > (collapsed + expanded) / 2;
              setState(() => _sheetHeight = null);
              if (open) { viewModel.expandSheet(); } else { viewModel.collapseSheet(); }
            },
            child: AnimatedContainer(
              duration: _sheetHeight == null ? const Duration(milliseconds: 220) : Duration.zero,
              constraints: BoxConstraints(
                minHeight: state.isCollapsed && _sheetHeight == null ? collapsed : 0,
                maxHeight: _sheetHeight ?? (state.isCollapsed ? collapsed : expanded),
              ),
              decoration: const BoxDecoration(color: FitColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: _journal(state)),
            ),
          )),
          IgnorePointer(
            ignoring: !state.isExerciseListOpen,
            child: AnimatedOpacity(
              opacity: state.isExerciseListOpen ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: GestureDetector(onTap: viewModel.closeExerciseList, child: const ColoredBox(color: Colors.black54)),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(
              ignoring: !state.isExerciseListOpen,
              child: AnimatedSlide(
                offset: state.isExerciseListOpen ? Offset.zero : const Offset(0, 1),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: GestureDetector(
                  onVerticalDragEnd: (details) { if ((details.primaryVelocity ?? 0) > 200) viewModel.closeExerciseList(); },
                  child: SizedBox(
                    height: constraints.maxHeight * .9,
                    child: Material(
                      color: FitColors.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      clipBehavior: Clip.antiAlias,
                      child: _exerciseList(state),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]);
      });
    }),
  );

  Widget _handle() => Center(child: Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 36, height: 4,
    decoration: BoxDecoration(color: FitColors.muted, borderRadius: BorderRadius.circular(4))));

  Widget _journal(WorkoutViewState state) {
    final exercise = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex];
    final sets = exercise?.planned.workingSets ?? [];
    return SingleChildScrollView(
      physics: state.isCollapsed ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 20), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: state.isCollapsed ? viewModel.expandSheet : viewModel.collapseSheet, child: _handle()),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(state.exerciseName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${state.totalSets} подхода · ${state.targetMinReps}–${state.targetMaxReps} повторений', style: const TextStyle(color: _muted)),
          const SizedBox(height: 20),
          const Text('Журнал выполнения', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Row(children: [SizedBox(width: 65, child: Text('Подход', style: TextStyle(color: _muted, fontSize: 12))), Expanded(child: Text('Повтор', style: TextStyle(color: _muted, fontSize: 12))), Expanded(child: Text('Вес, кг', style: TextStyle(color: _muted, fontSize: 12))), SizedBox(width: 48)]),
          const SizedBox(height: 6),
          for (var i = 0; i < (sets.isEmpty ? state.totalSets : sets.length); i++) _setRow(state, i),
          const SizedBox(height: 20),
          TextButton(onPressed: state.isBusy ? null : viewModel.finishExercise, child: const Text('Завершить упражнение')),
        ])),
      ],
    ));
  }

  Widget _setRow(WorkoutViewState state, int index) {
    final recorded = _recorded(state, index);
    final done = recorded?.outcome == WorkoutSetOutcome.performed ||
        (state.showsRecordedSet && index == state.setNumber - 1);
    final active = index == state.setNumber - 1 && !done && state.phase == WorkoutPhase.set;
    final sets = state.exercises.isEmpty ? null : state.exercises[state.exerciseIndex].planned.workingSets;
    final planned = sets != null && index < sets.length ? sets[index] : null;
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
      SizedBox(width: 65, child: Text('${index + 1}', style: const TextStyle(color: _muted))),
      Expanded(child: Align(alignment: Alignment.centerLeft, child: _numberField(
        active ? state.repetitions : recorded?.repetitions ?? planned?.minReps ?? 0,
        active && !state.isBusy, viewModel.setRepetitions, '${state.exerciseIndex}: Повторения подхода ${index + 1}'))),
      Expanded(child: Align(alignment: Alignment.centerLeft, child: _numberField(
        active ? state.weightKg : recorded?.weightKg?.round() ?? planned?.targetWeightKg?.round() ?? 0,
        active && !state.isBusy, viewModel.setWeight, '${state.exerciseIndex}: Вес подхода ${index + 1}'))),
      SizedBox(width: 48, child: IconButton.filledTonal(
        onPressed: active && !state.isBusy ? () { FocusScope.of(context).unfocus(); viewModel.logSet(); } : null,
        style: IconButton.styleFrom(backgroundColor: done ? FitColors.primary : FitColors.surfaceSoft, disabledBackgroundColor: done ? FitColors.primary : FitColors.surfaceSoft),
        icon: Icon(Icons.check, color: done ? Colors.white : _muted, size: 20),
      )),
    ]));
  }

  Widget _numberField(int value, bool enabled, ValueChanged<int> onChanged, String label) => SizedBox(
    width: 70, height: 40,
    child: TextFormField(
      key: ValueKey('$label-$enabled'), initialValue: '$value', enabled: enabled,
      keyboardType: TextInputType.number, textAlign: TextAlign.center,
      scrollPadding: const EdgeInsets.only(bottom: 100),
      decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        isDense: true, filled: true, fillColor: FitColors.surfaceSoft,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        semanticCounterText: label),
      onChanged: (text) { final number = int.tryParse(text); if (number != null) onChanged(number); },
    ),
  );

  Widget _exerciseList(WorkoutViewState state) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    GestureDetector(behavior: HitTestBehavior.opaque, onTap: viewModel.closeExerciseList, child: _handle()),
    const Padding(padding: EdgeInsets.fromLTRB(20, 14, 20, 8), child: Text('Все упражнения', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
    Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: state.exercises.length,
      itemBuilder: (context, index) {
        final item = state.exercises[index];
        final current = index == state.exerciseIndex;
        return ListTile(contentPadding: EdgeInsets.zero,
          leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: FitImage(url: item.exercise.imageUrl, width: 48, height: 48)),
          title: Text(item.exercise.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${item.planned.workingSets.length} подходов${current ? ' · сейчас' : ''}'),
          trailing: current ? const Icon(Icons.play_arrow, color: FitColors.accent) : null,
          onTap: state.isBusy ? null : () => viewModel.selectExercise(index));
      })),
  ]);
}
