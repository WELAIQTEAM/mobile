import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

/// Flutter owns drag recognition, auto-scroll, sibling movement and the drop
/// animation. Paint the destination in the gap its layout actually opens.
class WorkoutDragList extends StatefulWidget {
  const WorkoutDragList({
    super.key,
    required this.ids,
    required this.itemBuilder,
    required this.onReorder,
    required this.leadingSpace,
    this.padding = EdgeInsets.zero,
    this.inner = false,
    this.onSplitHover,
    this.onSplit,
  });

  final List<String> ids;
  final IndexedWidgetBuilder itemBuilder;
  final ReorderCallback onReorder;
  final EdgeInsets padding;
  final double Function(int index) leadingSpace;
  final bool inner;
  final ValueChanged<int?>? onSplitHover;
  final ValueChanged<int>? onSplit;

  @override
  State<WorkoutDragList> createState() => _WorkoutDragListState();
}

class _WorkoutDragListState extends State<WorkoutDragList> with SingleTickerProviderStateMixin {
  final _items = <String, GlobalKey>{};
  final _scroll = ScrollController();
  late final _frames = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
  int? _drag, _pointer;
  bool _splitHover = false, _splitCommitted = false;
  Animation<double>? _lift;
  double _extent = 0, _shortListEnd = 0;
  int _session = 0;

  RenderBox? _box(int index) => _items[widget.ids[index]]?.currentContext?.findRenderObject() as RenderBox?;

  void _start(int index) {
    final box = _box(index);
    if (box == null) return;
    final list = context.findRenderObject()! as RenderBox;
    final last = _box(widget.ids.length - 1);
    _shortListEnd = last == null
        ? list.size.height
        : last.localToGlobal(Offset.zero, ancestor: list).dy + last.size.height;
    _extent = box.size.height;
    _drag = index;
    _splitCommitted = false;
    _session++;
    _frames.forward(from: 0);
  }

  void _finish(int session) {
    if (!mounted || session != _session || _drag == null) return;
    _drag = null;
    _lift = null;
    _frames.stop();
    _frames.value = 0;
  }

  Iterable<({Rect rect, double opacity})> _slots(Size size) sync* {
    final drag = _drag;
    if (drag == null || drag >= widget.ids.length || !_scroll.hasClients) return;
    final lift = _lift;
    if (lift != null && lift.isDismissed) return;
    final dropOpacity = lift?.status == AnimationStatus.reverse ? lift!.value : 1.0;
    final list = context.findRenderObject()! as RenderBox;
    final position = _scroll.position;
    double? previous = widget.padding.top - position.pixels;
    final inset = widget.leadingSpace(drag);
    for (var i = 0; i <= widget.ids.length; i++) {
      if (i == drag) continue;
      final end = i == widget.ids.length;
      final box = end ? null : _box(i);
      if (!end && (box == null || !box.attached || !box.hasSize)) {
        previous = null;
        continue;
      }
      final top = end
          ? (position.maxScrollExtent > 0
                ? size.height + position.maxScrollExtent - position.pixels - widget.padding.bottom
                : _shortListEnd)
          : box!.localToGlobal(Offset.zero, ancestor: list).dy;
      if (previous != null && top > previous + .1) {
        // Siblings translate inside their sliver cells. The cell itself stays
        // at its layout position throughout the swap, including auto-scroll.
        RenderObject? cell = box;
        while (cell?.parent is RenderBox) {
          cell = cell!.parent;
        }
        final naturalTop = cell is RenderBox ? cell.localToGlobal(Offset.zero, ancestor: list).dy : top;
        final slotTop = i < drag ? naturalTop : naturalTop - _extent;
        final destinationInset = widget.inner && (slotTop - widget.padding.top + position.pixels).abs() < .5
            ? 0.0
            : inset;
        final rect = Rect.fromLTWH(
          widget.padding.left,
          slotTop + destinationInset,
          size.width - widget.padding.horizontal,
          _extent - inset,
        );
        if (rect.overlaps(Offset.zero & size)) {
          yield (rect: rect, opacity: dropOpacity * ((top - previous) / _extent).clamp(0.0, 1.0));
        }
      }
      previous = end ? null : top + box!.size.height;
    }
  }

  @override
  void didUpdateWidget(WorkoutDragList old) {
    super.didUpdateWidget(old);
    final ids = widget.ids.toSet();
    _items.removeWhere((id, _) => !ids.contains(id));
  }

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final radius = widget.inner ? 12.0 : 20.0;
    void animateGap() {
      if (_drag != null) _frames.forward(from: 0);
    }

    return Listener(
      onPointerDown: (e) => _pointer ??= e.pointer,
      onPointerMove: (e) {
        animateGap();
        if (e.pointer != _pointer || _drag == null || widget.onSplit == null) return;
        final box = context.findRenderObject()! as RenderBox;
        final point = box.globalToLocal(e.position);
        final beyond = point.dy - box.size.height;
        final hover =
            beyond >= (_splitHover ? -_extent / 2 : 4) &&
            beyond <= _extent + 48 &&
            point.dx >= 0 &&
            point.dx <= box.size.width;
        if (_splitHover == hover) return;
        _splitHover = hover;
        widget.onSplitHover?.call(hover ? _drag : null);
      },
      onPointerCancel: (e) {
        if (e.pointer != _pointer) return;
        _pointer = null;
        if (_splitHover) widget.onSplitHover?.call(null);
        _splitHover = false;
      },
      onPointerUp: (e) {
        if (e.pointer != _pointer) return;
        _pointer = null;
        animateGap();
        if (!_splitHover) return;
        _splitHover = false;
        _splitCommitted = true;
        widget.onSplitHover?.call(null);
        if (_drag case final index?) widget.onSplit?.call(index);
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (_) {
          animateGap();
          return false;
        },
        child: CustomPaint(
          foregroundPainter: _SlotPainter(_frames, _slots, radius, colors.bgAccentSubtle, colors.borderAccent),
          child: ReorderableListView.builder(
            dragBoundaryProvider: widget.onSplit == null ? null : (_) => null,
            scrollController: _scroll,
            shrinkWrap: widget.inner,
            physics: widget.inner ? const NeverScrollableScrollPhysics() : null,
            padding: widget.padding,
            buildDefaultDragHandles: false,
            itemCount: widget.ids.length,
            onReorderStart: _start,
            onReorderItem: (from, to) {
              // Once the list restores its rows, skipping the old index would
              // paint a phantom slot over the row that moved into that space.
              _finish(_session);
              if (!_splitCommitted) widget.onReorder(from, to);
            },
            proxyDecorator: (child, index, animation) {
              _lift = animation;
              final session = _session;
              return _LiftedItem(
                animation: animation,
                inset: widget.leadingSpace(index),
                radius: radius,
                onRemove: () => _finish(session),
                child: child,
              );
            },
            itemBuilder: (context, i) => SizedBox(
              key: _items.putIfAbsent(widget.ids[i], GlobalKey.new),
              child: widget.itemBuilder(context, i),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _frames.dispose();
    _scroll.dispose();
    super.dispose();
  }
}

class _LiftedItem extends StatefulWidget {
  const _LiftedItem({
    required this.animation,
    required this.inset,
    required this.radius,
    required this.onRemove,
    required this.child,
  });
  final Animation<double> animation;
  final double inset, radius;
  final VoidCallback onRemove;
  final Widget child;

  @override
  State<_LiftedItem> createState() => _LiftedItemState();
}

class _LiftedItemState extends State<_LiftedItem> {
  @override
  void dispose() {
    final callback = widget.onRemove;
    WidgetsBinding.instance.addPostFrameCallback((_) => callback());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final radius = BorderRadius.circular(widget.radius);
    return AnimatedBuilder(
      animation: widget.animation,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOut.transform(widget.animation.value);
        return Transform.scale(
          scale: 1 + .03 * t,
          child: Stack(
            children: [
              Positioned.fill(
                top: widget.inset,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: colors.bgSecondary,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .55 * t),
                        offset: Offset(0, 16 * t),
                        blurRadius: 32 * t,
                      ),
                    ],
                  ),
                ),
              ),
              ClipRect(
                clipper: _CardClip(widget.inset),
                child: Material(type: MaterialType.transparency, child: child),
              ),
              Positioned.fill(
                top: widget.inset,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: colors.borderAccent.withValues(alpha: colors.borderAccent.a * t)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Section titles and spacing belong to the list, above the lifted card.
class _CardClip extends CustomClipper<Rect> {
  const _CardClip(this.top);
  final double top;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, top, size.width, size.height);
  @override
  bool shouldReclip(_CardClip old) => old.top != top;
}

class _SlotPainter extends CustomPainter {
  _SlotPainter(Listenable? frames, this.slots, this.radius, this.fill, this.stroke) : super(repaint: frames);
  final Iterable<({Rect rect, double opacity})> Function(Size) slots;
  final double radius;
  final Color fill, stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final (:rect, :opacity) in slots(size)) {
      if (rect.shortestSide <= 1.5) continue;
      final shape = RRect.fromRectAndRadius(rect.deflate(.75), Radius.circular(radius));
      canvas.drawRRect(shape, Paint()..color = fill.withValues(alpha: fill.a * opacity));
      final metric = (Path()..addRRect(shape)).computeMetrics().first;
      final dashes = Path();
      for (double d = 0; d < metric.length; d += 10) {
        dashes.addPath(metric.extractPath(d, d + 6), Offset.zero);
      }
      canvas.drawPath(
        dashes,
        Paint()
          ..color = stroke.withValues(alpha: stroke.a * opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SlotPainter old) => true;
}

class WorkoutDropOutline extends StatelessWidget {
  const WorkoutDropOutline({super.key, required this.fill, required this.child});
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _SlotPainter(
      null,
      (size) => [(rect: Offset.zero & size, opacity: 1.0)],
      20,
      fill,
      UiKitTheme.of(context).colors.borderAccent,
    ),
    child: child,
  );
}
