# Build Notes

## App

- Name: AI Food Companion
- Android application id: `com.aifoodcompanion.app`
- Android minSdk: 23
- Android permission added: `INTERNET` only
- Backend/AI status: mock-only frontend MVP
- Login: not connected
- Release signing: not configured yet

## Run The App

```powershell
flutter pub get
flutter run
```

## Build Debug APK

```powershell
flutter clean
flutter pub get
flutter analyze
flutter build apk --debug
```

Debug APK output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Release APK

Release APK/AAB signing is intentionally not set up yet. Configure Android signing keys later before Play Store or production distribution.

## Notes

- App data is stored locally with SharedPreferences.
- Food parsing, mess parsing, weekly insights, and AI features are mock services only.
- Camera and microphone permissions are not added because image/voice logging are Coming Soon placeholders.
- If `android/local.properties` is missing, running Flutter commands normally regenerates it. If needed, add `flutter.sdk=C:\\path\\to\\flutter` manually.
