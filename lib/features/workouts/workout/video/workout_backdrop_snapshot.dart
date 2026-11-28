import 'package:flutter/widgets.dart';

/// Reuses the last painted backdrop while the workout panel moves over it.
class WorkoutBackdropSnapshot extends StatefulWidget {
  const WorkoutBackdropSnapshot({super.key, required this.frozen, required this.child});

  final bool frozen;
  final Widget child;

  @override
  State<WorkoutBackdropSnapshot> createState() => _WorkoutBackdropSnapshotState();
}

class _WorkoutBackdropSnapshotState extends State<WorkoutBackdropSnapshot> {
  late final _controller = SnapshotController(allowSnapshotting: widget.frozen);

  @override
  void didUpdateWidget(WorkoutBackdropSnapshot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.allowSnapshotting = widget.frozen;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: _controller,
    mode: SnapshotMode.permissive,
    autoresize: true,
    child: widget.child,
  );
}
