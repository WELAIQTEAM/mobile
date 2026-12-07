import 'dart:ui' as ui;
import 'package:fitai/features/journal/journal_typography.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

enum JournalCardStyle { photo, stats, muscles }

class JournalShareView extends StatefulWidget {
  const JournalShareView({super.key, required this.state, required this.onDone, required this.onError});
  final WorkoutJournalDetailsViewState state;
  final VoidCallback onDone;
  final ValueChanged<DisplayableError> onError;
  @override
  State<JournalShareView> createState() => _JournalShareViewState();
}

class _JournalShareViewState extends State<JournalShareView> {
  final _card = GlobalKey();
  var style = JournalCardStyle.photo, busy = false;
  bool saved = false;
  Future<void> export({bool toGallery = false}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final boundary = _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final origin = boundary.localToGlobal(Offset.zero) & boundary.size;
      final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final data = bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
      if (toGallery) {
        await Gal.putImageBytes(data, name: 'workout-${widget.state.workout!.id}');
        if (mounted) setState(() => saved = true);
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(data, mimeType: 'image/png')],
            fileNameOverrides: ['workout.png'],
            sharePositionOrigin: origin,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        widget.onError(
          DisplayableError(
            message: toGallery
                ? 'Не удалось сохранить изображение. Проверьте доступ к фотографиям.'
                : 'Не удалось поделиться карточкой.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitScaffold(
      backgroundColor: t.workoutHeaderSurface,
      bodyBuilder: (context, insets) => LayoutBuilder(
        builder: (context, box) {
          final height = (box.maxHeight - insets.vertical - 320).clamp(240.0, 454.0);
          final width = (height * 9 / 16).clamp(100.0, box.maxWidth - 32);
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: insets.top + 12,
              left: insets.left + 16,
              right: insets.right + 16,
              bottom: insets.bottom + 4,
            ),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.colors.bgAccentSubtle,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, right: 12, top: 4, bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: t.colors.bgAccent),
                        Text('Workout saved', style: t.type.caption.accent),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text('SHOW IT OFF', style: t.type.h2.main),
                const SizedBox(height: 26),
                SizedBox(
                  width: width,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: t.colors.textOnAccent.withValues(alpha: .6),
                          offset: const Offset(0, 21.6),
                          blurRadius: 43.2,
                        ),
                      ],
                    ),
                    child: RepaintBoundary(
                      key: _card,
                      child: JournalShareCard(state: widget.state, style: style),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  spacing: 8,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final v in JournalCardStyle.values)
                      InkWell(
                        onTap: busy
                            ? null
                            : () => setState(() {
                                style = v;
                                saved = false;
                              }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: v == style ? t.colors.bgControlStrong : null,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Text(switch (v) {
                            JournalCardStyle.photo => 'Photo',
                            JournalCardStyle.stats => 'Stats',
                            JournalCardStyle.muscles => 'Muscles',
                          }, style: v == style ? t.type.caption.main : t.type.caption.secondary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (label, icon) in [
                      ('Stories', Icons.photo_camera_outlined),
                      ('Messages', Icons.chat_bubble_outline),
                      ('Save image', saved ? Icons.check : Icons.download_outlined),
                      ('Copy link', Icons.link),
                      ('More', Icons.more_horiz),
                    ])
                      Expanded(
                        child: Column(
                          children: [
                            UiKitGradientSurface(
                              blur: false,
                              child: IconButton(
                                tooltip: label,
                                onPressed: busy || label == 'Copy link'
                                    ? null
                                    : () => export(toGallery: label == 'Save image'),
                                icon: Icon(icon, size: 21),
                                style: IconButton.styleFrom(
                                  backgroundColor: label == 'Stories' ? t.colors.bgAccent : null,
                                  foregroundColor: label == 'Stories' ? t.colors.textOnAccent : null,
                                  minimumSize: const Size(56, 56),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              child: Text(
                                label == 'Save image' && saved ? 'Saved' : label,
                                style: t.type.caption.main,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: UiKitButton(
                    label: 'Done',
                    onPressed: busy ? null : widget.onDone,
                    variant: UiKitButtonVariant.glass,
                    height: 52,
                    borderRadius: 100,
                    blur: false,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class JournalShareCard extends StatelessWidget {
  const JournalShareCard({super.key, required this.state, required this.style});
  final WorkoutJournalDetailsViewState state;
  final JournalCardStyle style;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), w = state.workout!, m = state.metrics;
    final date = w.finishedAt ?? w.scheduledDate;
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: FittedBox(
        child: Container(
          width: 255,
          height: 454,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: t.workoutHeaderSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.colors.borderMain),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (style == JournalCardStyle.photo) Assets.workout.sharePhoto.image(fit: BoxFit.cover),
              if (style == JournalCardStyle.muscles)
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final image in workoutMuscleImages(w).take(2))
                        Image(
                          image: image,
                          width: 85,
                          height: 165,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final alpha in [.55, .15, .75, .98]) t.workoutHeaderSurface.withValues(alpha: alpha),
                    ],
                    stops: const [0, .35, .60, 1],
                  ),
                ),
              ),
              if (style != JournalCardStyle.muscles)
                Positioned(
                  top: 98,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 128,
                      height: 128,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FittedBox(
                            child: SizedBox.square(
                              dimension: 280,
                              child: CompletionRing(done: m.done, total: m.total, showLabel: false),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${m.done}', style: t.text.shareCount),
                              Text('SETS', style: t.type.overline.main.copyWith(fontSize: 9.72)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 15, bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(color: t.colors.bgAccent, borderRadius: BorderRadius.circular(8)),
                          child: Text('W', style: t.text.shareBrandMark),
                        ),
                        const SizedBox(width: 8),
                        Text('WELAIQ', style: t.type.h4.main.copyWith(fontSize: 15.12, letterSpacing: .756)),
                        const Spacer(),
                        if (date != null)
                          Text(
                            journalEditorDate(date, weekday: false),
                            style: t.type.caption.main.copyWith(fontSize: 10.8),
                          ),
                      ],
                    ),
                    const Spacer(),
                    if (state.programPeriod case final period?) ...[
                      Text(period.toUpperCase(), style: t.type.overline.accent),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      w.title.toUpperCase(),
                      style: t.text.shareTitle.copyWith(height: .91),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      children: [
                        for (final v in [
                          (journalElapsed(w.duration), 'time'),
                          (journalMetricNumber(m.volume), 'kg'),
                          ('${m.reps}', 'reps'),
                        ])
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v.$1, style: t.text.shareMetric),
                              Text(v.$2, style: t.type.finePrint.main.copyWith(fontSize: 9.72)),
                            ],
                          ),
                      ],
                    ),
                    if (state.personalBests > 0) ...[
                      const SizedBox(height: 12),
                      DecoratedBox(
                        decoration: BoxDecoration(color: t.colors.bgAccent, borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8, right: 12, top: 4, bottom: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, size: 12, color: t.colors.textOnAccent),
                              const SizedBox(width: 8),
                              Text(
                                '${state.personalBests} personal best${state.personalBests == 1 ? '' : 's'}',
                                style: t.type.caption.onAccent.copyWith(fontSize: 10.8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
