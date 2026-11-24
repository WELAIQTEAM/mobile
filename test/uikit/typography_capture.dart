import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Records the spans actually passed to the paragraph and text-input renderers.
void captureTypography(RenderBox root, String name) {
  final rows = <Map<String, Object?>>[];
  void visit(RenderObject object, double opacity) {
    if (object is RenderOffstage && object.offstage) return;
    if (object is RenderOpacity) opacity *= object.opacity;
    if (object is RenderAnimatedOpacity) opacity *= object.opacity.value;
    if (opacity <= 0) return;
    if (object is RenderBox && object.hasSize && (object is RenderParagraph || object is RenderEditable)) {
      final span = object is RenderParagraph ? object.text : (object as RenderEditable).text;
      final transform = object.getTransformTo(root);
      var offset = 0;
      void record(InlineSpan span, TextStyle inherited) {
        final style = inherited.merge(span.style);
        if (span is! TextSpan) {
          offset += span.toPlainText(includeSemanticsLabels: false).length;
          return;
        }
        final value = span.text ?? '';
        if (value.isNotEmpty) {
          final selection = TextSelection(baseOffset: offset, extentOffset: offset + value.length);
          offset += value.length;
          final boxes = object is RenderParagraph
              ? object.getBoxesForSelection(selection)
              : (object as RenderEditable).getBoxesForSelection(selection);
          if (boxes.isNotEmpty) {
            final local = boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
            final rect = MatrixUtils.transformRect(transform, local);
            if (rect.isFinite && rect.overlaps(Offset.zero & root.size)) {
              final ancestors = <String>[];
              final creator = object.debugCreator;
              if (creator is DebugCreator) {
                creator.element.visitAncestorElements((element) {
                  final widget = element.widget.runtimeType.toString();
                  if (widget.startsWith('UiKit') ||
                      widget.startsWith('Workout') ||
                      widget.startsWith('Journal') ||
                      widget.startsWith('Home') ||
                      widget.startsWith('Progress') ||
                      widget.startsWith('_')) {
                    if (!widget.startsWith('_Inherited') && !widget.startsWith('_Ink')) ancestors.add(widget);
                  }
                  return ancestors.length < 10;
                });
              }
              rows.add({
                'text': value,
                'bounds': [rect.left, rect.top, rect.width, rect.height],
                'family': style.fontFamily,
                'fallback': style.fontFamilyFallback,
                'weight':
                    style.fontVariations?.where((v) => v.axis == 'wght').firstOrNull?.value ??
                    style.fontWeight?.value ??
                    400,
                'size': style.fontSize == null
                    ? null
                    : (object is RenderParagraph ? object.textScaler : (object as RenderEditable).textScaler).scale(
                            style.fontSize!,
                          ) *
                          transform.getColumn(1).xyz.length,
                'argb': (style.foreground?.color ?? style.color)?.toARGB32(),
                'opacity': opacity,
                'widget': ancestors.join('/'),
              });
            }
          }
        }
        for (final child in span.children ?? const <InlineSpan>[]) {
          record(child, style);
        }
      }

      if (span != null) record(span, const TextStyle());
    }
    object.visitChildren((child) => visit(child, opacity));
  }

  visit(root, 1);
  final directory = Directory('test/uikit/.goldens/audit/typography')..createSync(recursive: true);
  File('${directory.path}/$name.json').writeAsStringSync(jsonEncode(rows));
}
