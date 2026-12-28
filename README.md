# PULSE — Your Music, Your Way

PULSE is an Android-focused local music player built with Flutter. It scans audio indexed by Android MediaStore and provides a futuristic purple-and-cyan listening interface.

## Current starter scope
- Local audio library scanning through `on_audio_query`
- Playback foundation using `just_audio`
- Search and basic in-app playback controls
- Android audio permissions for supported Android versions

## Requirements
- Flutter 3.50.3 or compatible stable release
- Android Studio and Android SDK

## Run locally
```bash
flutter pub get
flutter run
```

## Important status
This is an early starter project, not a released app. It has not yet been compiled or device-tested. Background playback, notification and lock-screen controls, persistent playlists/favourites, equalizer support, and robust removable-SD-card handling remain follow-up work. Removable storage visibility depends on Android MediaStore indexing and device permissions.
