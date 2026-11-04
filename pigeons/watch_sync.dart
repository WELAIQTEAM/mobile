import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'fitai',
    dartOut: 'lib/core/watch_sync/watch_sync.g.dart',
    kotlinOut:
        'android/app/src/main/kotlin/com/fitai/fitai/watchsync/WatchSync.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.fitai.fitai.watchsync'),
  ),
)
@HostApi()
abstract class WatchSyncHostApi {
  @async
  void sendMessage(String message);
}
