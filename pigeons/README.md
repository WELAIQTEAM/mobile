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
