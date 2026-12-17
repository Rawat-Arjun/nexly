# nexly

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

## Backend authentication development

The app uses `API_BASE_URL` to reach the Fastify backend. Its development
default is `http://10.0.2.2:3000` on the Android emulator and
`http://127.0.0.1:3000` on other platforms. Override it when running Flutter:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

For a physical device, use a backend host reachable from that device. Use an
HTTPS backend URL for release builds; cleartext HTTP is enabled only in the
Android debug manifest.
