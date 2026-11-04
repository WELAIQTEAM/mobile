# Watch sync Pigeon contract

Generate the Dart and Android bindings from the project root after changing
`watch_sync.dart`:

```sh
fvm dart run pigeon --input pigeons/watch_sync.dart
```

`WatchSync.sendHelloWorld()` calls the Android host API, which sends a message
to reachable watches advertising the `fitai_receive_messages` capability.
Wear OS receives messages at `/hello` and displays the last one. MessageClient
does not queue offline messages or confirm that the watch processed them.
There is no iOS implementation yet.

`WatchSync.startWorkout()` passes the complete workout returned by the server to
the Android host after a successful start. Android maps it into the shared workout transfer model and writes an urgent
Data Layer item at `/workout/start`. Wear OS validates and stores the latest
received workout; the workout UI does not yet consume it. A successful write
means the item was accepted locally, not that a watch received it. Data Layer
can synchronize it later when devices reconnect. Dates use ISO 8601 strings,
and numeric measurements use doubles in the Pigeon contract.
