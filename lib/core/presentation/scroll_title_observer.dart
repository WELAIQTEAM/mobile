import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Tracks when the keyed title scrolls above the top inset.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ScrollTitleObserver extends StatefulWidget {
  const ScrollTitleObserver({super.key, required this.topInset, required this.builder});
  final double topInset;
  final Widget Function(GlobalKey titleKey, ValueListenable<bool> showToolbar) builder;

  @override
  State<ScrollTitleObserver> createState() => _ScrollTitleObserverState();
}

class _ScrollTitleObserverState extends State<ScrollTitleObserver> {
  final _titleKey = GlobalKey();
  final _showToolbar = ValueNotifier(false);
  bool _checkScheduled = false;

  void _scheduleVisibilityCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      final title = _titleKey.currentContext?.findRenderObject() as RenderBox?;
      final viewport = context.findRenderObject() as RenderBox?;
      if (title == null || viewport == null || !title.hasSize) return;
      final bottom = title.localToGlobal(Offset(0, title.size.height), ancestor: viewport).dy;
      _showToolbar.value = bottom <= widget.topInset;
    });
  }

  @override
  void dispose() {
    _showToolbar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _scheduleVisibilityCheck();
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) {
        if (event.depth == 0 && event.metrics.axis == Axis.vertical) _scheduleVisibilityCheck();
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (event) {
          if (event.depth == 0 && event.metrics.axis == Axis.vertical) _scheduleVisibilityCheck();
          return false;
        },
        child: widget.builder(_titleKey, _showToolbar),
      ),
    );
  }
}
