# fitai

## Local development services

The backend API uses `http://localhost:8000/`. The development Logto
application uses `http://localhost:3001/`, app ID
`stblbucq7qo4sbbjxtex7`, and redirect URI `com.fitai.fitai://callback`.
Its API resource is `https://api.fitness.local`, matching the backend's
`LOGTO_AUDIENCE`. Register that exact API resource in the local Logto console.
Logto settings for each environment are centralized in
`lib/core/data/api_endpoints.dart`. The local debug launch configurations in
`.vscode/launch.json` select `APP_ENV=development` and set the backend API URL.
Production uses `https://api.mindoo.ru` and Logto at `https://auth.mindoo.ru`
with API resource `https://api.fitness.local`. Select it with
`--dart-define=APP_ENV=production`. Production defaults can be overridden using
`API_ENDPOINT_PRODUCTION` and `LOGTO_*_PRODUCTION` dart defines. Staging
requires its API and Logto settings to be supplied through dart defines.

- Choose **Debug iOS Simulator (local services)** for the iOS simulator.
- Choose **Debug Android (local services)** for an Android emulator. Its launch
  task forwards emulator ports 8000 and 3001 to the host with `adb reverse`.
  When launching from Android Studio or the terminal, run
  `bash .vscode/forward_local_ports.sh` before starting the app; VS Code's
  `preLaunchTask` does not run for those launch methods.

For a physical device, provide a reachable HTTPS Logto URL through
`LOGTO_ENDPOINT_DEVELOPMENT` or change its default in `ApiEndpoints`. Keep
`LOGTO_REDIRECT_URI_DEVELOPMENT` equal to the URI configured for the Logto
application. Also provide a reachable backend URL through
`API_ENDPOINT_DEVELOPMENT`.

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
