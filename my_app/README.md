# my_app

## Run with the Laravel API

Start Laravel from `srd104_api`:

```powershell
composer install
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
php artisan key:generate
php artisan migrate
php artisan storage:link
php artisan serve --host=0.0.0.0 --port=8000
```

The Flutter app defaults to Android Emulator's `10.0.2.2`. Run it from `my_app`:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/
```

For a physical Android device on the same network, replace the host with the
computer's LAN IPv4 address:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/
```

Replace `192.168.1.20` with the address shown by `ipconfig` on the computer
running Laravel. Allow inbound TCP port 8000 through the computer's firewall.
Run `flutter pub get` from `my_app` before starting the Flutter app.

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
