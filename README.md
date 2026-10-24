# fitai

## Local development services

The backend API uses `http://localhost:8000/`. The development Logto
application uses `http://localhost:3001/`, app ID
`stblbucq7qo4sbbjxtex7`, and redirect URI `com.fitai.fitai://callback`.
Its API resource is `https://api.fitness.local`, matching the backend's
`LOGTO_AUDIENCE`. Register that exact API resource in the local Logto console.
These values are set in the two local debug launch configurations in
`.vscode/launch.json`.

- Choose **Debug iOS Simulator (local services)** for the iOS simulator.
- Choose **Debug Android (local services)** for an Android emulator. Its launch
  task forwards emulator ports 8000 and 3001 to the host with `adb reverse`.
  When launching from Android Studio or the terminal, run
  `bash .vscode/forward_local_ports.sh` before starting the app; VS Code's
  `preLaunchTask` does not run for those launch methods.

For a physical device, supply a reachable HTTPS Logto URL through
`LOGTO_ENDPOINT`. Keep `LOGTO_REDIRECT_URI` equal to the URI configured for the
Logto application. For a physical device, also provide a reachable backend
URL through `API_ENDPOINT_DEVELOPMENT`.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
