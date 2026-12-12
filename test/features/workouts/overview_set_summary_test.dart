import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../uikit/scenes/overview_design_scene.dart';

void main() {
  testWidgets('Six targets wrap only between sets in a narrow card', (tester) async {
    final label = overviewTargets([(40, 12), (50, 10), (55, 10), (60, 8), (65, 6), (70, 5)]);
    expect(label.replaceAll('\u00a0', ' '), '40 kg × 12, 50 × 10, 55 × 10, 60 × 8, 65 × 6, 70 × 5');
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 310,
            child: UiKitExerciseCard(
              row: UiKitOverviewExerciseRow(title: 'Squat hold', subtitle: label, onActions: () {}),
            ),
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    var offset = 0;
    final lines = <double>{};
    for (final target in label.split(', ')) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: offset, extentOffset: offset + target.length),
      );
      expect(boxes, hasLength(1), reason: target);
      lines.add(boxes.single.top);
      offset += target.length + 2;
    }
    expect(lines.length, greaterThan(1));
  });
}
