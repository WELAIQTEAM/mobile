import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/workout/list/workout_leave_sheet.dart';
import 'package:fitai/features/workouts/workout/workout_back_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('Back closes the video journal, then shows the workout list on ${platform.name}', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          navigatorKey: navigator,
          home: const Scaffold(body: Text('Overview')),
        ),
      );
      var video = true;
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => StatefulBuilder(
            builder: (_, setState) => Scaffold(
              body: video
                  ? WorkoutJournalPanel(
                      onBack: () => setState(() => video = false),
                      insets: EdgeInsets.zero,
                      dock: const Text('Log set'),
                      headerBuilder: (_) => const Text('Journal'),
                      content: const SizedBox(height: 800),
                    )
                  : const Text('Workout list'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final sheet = tester.widget<DraggableScrollableSheet>(find.byType(DraggableScrollableSheet));
      sheet.controller!.jumpTo(1);
      await tester.pumpAndSettle();
      Future<void> back() async {
        if (platform == TargetPlatform.iOS) {
          await tester.dragFrom(const Offset(4, 220), const Offset(160, 0));
        } else {
          await tester.binding.handlePopRoute();
        }
        await tester.pumpAndSettle();
      }

      await back();
      expect(sheet.controller!.size, closeTo(sheet.minChildSize, .0001));
      expect(find.text('Workout list'), findsNothing);
      await back();
      expect(find.text('Workout list'), findsOneWidget);
      expect(find.text('Overview'), findsNothing);
    });
    testWidgets('Back from the workout list asks before leaving on ${platform.name}', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          navigatorKey: navigator,
          home: const Scaffold(body: Text('Overview')),
        ),
      );
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (context) {
            return WorkoutBackScope(
              onBack: () async {
                final leave = await showWorkoutLeaveSheet(context, '0:12', const Stream.empty());
                if (leave == WorkoutPromptChoice.confirm && context.mounted) Navigator.of(context).pop();
              },
              child: const Scaffold(body: Text('Workout list')),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      Future<void> back() async {
        if (platform == TargetPlatform.iOS) {
          await tester.dragFrom(const Offset(4, 220), const Offset(160, 0));
        } else {
          await tester.binding.handlePopRoute();
        }
        await tester.pumpAndSettle();
      }

      if (platform == TargetPlatform.iOS) {
        await tester.dragFrom(const Offset(120, 220), const Offset(160, 0));
        await tester.dragFrom(const Offset(3, 220), const Offset(2, 120));
        await tester.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsNothing);
      }
      await back();
      expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
      await tester.tap(find.text('KEEP TRAINING'));
      await tester.pumpAndSettle();
      expect(find.text('Workout list'), findsOneWidget);
      await back();
      await tester.tap(find.text('LEAVE FOR NOW'));
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsOneWidget);
    });
  }
}
