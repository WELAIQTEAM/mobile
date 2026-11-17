# Watch sync Pigeon contract

Generate the Dart and Android bindings from the project root after changing
`watch_sync.dart` (or run `make generate` to regenerate all project bindings):

```sh
fvm dart run pigeon --input pigeons/watch_sync.dart
```

`WatchSync.startWorkout()` passes the complete workout returned by the server to
the Android host after a successful start. Android maps it into the shared workout transfer model and writes an urgent
Data Layer item at `/workout/start`. Wear OS validates and stores the latest
received workout and opens the workout screen from the waiting screen. The
workout screen still displays prototype data. A successful write
means the item was accepted locally, not that a watch received it. Data Layer
can synchronize it later when devices reconnect. Workout dates use ISO 8601 strings. Set execution timestamps use Unix epoch
milliseconds (`startedAtMs` and `finishedAtMs`), and numeric measurements use
doubles in the Pigeon contract.
