FoalVision Flutter - Debug APK build instructions
------------------------------------------------

This archive contains the Flutter source code for FoalVision (prototype).
I could not run 'flutter build' here (Flutter SDK not installed in this environment), so please follow these steps on your PC:

1) Install Flutter SDK: https://flutter.dev/docs/get-started/install
2) Extract this project to a folder, e.g., C:\projects\foalvision
3) From that folder run:
   flutter pub get
4) Connect your Android phone (enable developer mode and USB debugging), or run an emulator.
5) Build and install debug APK:
   flutter build apk --debug
   flutter install
   OR directly run:
   flutter run --release  (for release on connected device)
6) The debug APK will be in build/app/outputs/flutter-apk/app-debug.apk after building.

Notes:
- This project uses placeholder/dummy AI. To add real TFLite models, put them into assets/models and update lib/services/model_service.dart
- App name set to 'FoalVision AI' and includes placeholder assets. Replace icons in android/app/src/main/res as needed.