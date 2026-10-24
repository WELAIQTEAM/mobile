import 'dart:async';

class TaskQueue<T> {
  Future<void> _tail = Future<void>.value();

  /// Request [computation] to be run exclusively.
  ///
  /// Waits for all previously requested operations to complete,
  /// then runs the operation and completes the returned future with the
  /// result.
  Future<T> run(Future<T> Function() computation) {
    final result = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        result.complete(await computation());
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }
}
