# Practice 14 — Ship It

Flutter Users application prepared for production release.

## Application Information

- Application: Users
- Application ID: kz.kazykhan.users
- Version: 1.0.1+2
- API: JSONPlaceholder

## Features

- Authentication and secure storage
- User management
- Offline caching
- Profile and camera permissions
- Dark mode
- Environment configuration
- About screen and licenses
- Custom launcher icon and splash screen
- Android release signing
- Obfuscation and debug symbols

## Run

flutter run

## Fake Mode

flutter run --dart-define=USE_FAKES=true

## Local Environment

flutter run --dart-define-from-file=env/local.json

## Production Build

flutter build apk --release --dart-define-from-file=env/prod.json

## Testing

flutter analyze
flutter test
sh tool/check_layers.sh

## Release Results

- Universal APK: 53.6 MB
- ARM64 APK: 18.0 MB
- ARMv7 APK: 15.1 MB
- x86_64 APK: 19.4 MB
- Android App Bundle: 52.4 MB
- 11 automated tests passed
- Release successfully launched on Pixel 9 emulator

Signing credentials are excluded from Git.
