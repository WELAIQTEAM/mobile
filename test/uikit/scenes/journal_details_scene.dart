import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/journal/details/workout_journal_details_page.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'active_workout_scene.dart';

Future<Widget> journalDetailsScene(Map<String, ImageProvider> photos, String scenario) async {
  final review = scenario == 'review';
  final (workout, _) = await buildWorkoutSceneData(
    photos,
    programId: scenario == 'history' ? 'program' : null,
    completedAt: scenario != 'edited' ? DateTime(2024, 12, 10) : DateTime(2026, 11, 20),
  );
  var state = WorkoutJournalDetailsPresentationViewState(
    workout: workout,
    programs: [
      if (scenario == 'history')
        TrainingProgram(
          id: 'program',
          title: 'Program',
          status: 'active',
          startDate: DateTime(2024, 11, 26),
          durationWeeks: 12,
          phases: const [],
          counts: const (total: 1, finished: 1, skipped: 0),
        ),
    ],
    isLoading: false,
    mode: review ? JournalDetailsMode.review : JournalDetailsMode.history,
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
      child: Theme(
        data: fitTheme(),
        child: StatefulBuilder(
          builder: (_, setState) => JournalDetailsLayout(
            state: state,
            onBack: () {},
            onLoad: () {},
            onSave: () {},
            onShare: () {},
            onNote: (_, __) {},
            onChange: (set, value) => setState(() => state = state.copyWith(edits: {...state.edits, set.id: value})),
          ),
        ),
      ),
    ),
  );
}

Future<void> editJournalScene(WidgetTester tester) async {
  final set = find.byKey(const ValueKey('deadlift-1'));
  final weight = find.descendant(of: set, matching: find.byType(EditableText)).first;
  await tester.tap(weight);
  tester.state<EditableTextState>(weight).updateEditingValue(const TextEditingValue(text: '75'));
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.dragFrom(
    tester.getTopLeft(find.byKey(const ValueKey('deadlift-2'))) + const Offset(100, 18),
    const Offset(-95, 0),
  );
  await tester.pumpAndSettle();
  expect(find.text('Delete').hitTestable(), findsOneWidget);
  expect(find.text('SAVE CHANGES').hitTestable(), findsOneWidget);
}

Size journalDetailsSize(String scenario) => Size(393, switch (scenario) {
  'review' => 2534,
  'history' => 2478,
  _ => 852,
});
