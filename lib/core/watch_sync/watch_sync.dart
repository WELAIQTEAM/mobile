import 'watch_sync.g.dart';

/// Sends messages to the companion watch through the platform implementation.
class WatchSync {
  WatchSync({WatchSyncHostApi? api}) : _api = api ?? WatchSyncHostApi();

  final WatchSyncHostApi _api;

  Future<void> sendHelloWorld() => _api.sendMessage('Hello world');
}
