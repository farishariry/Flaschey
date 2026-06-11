# API Integration — Final Notes (Task #28)

## Status
All screens (auth, home feed, trink posting, profile, connections, tumblers,
leaderboard, memories, DM/inbox) are now wired to the Laravel API via the
service classes in `lib/services/`.

## 1. Configure the API base URL
Edit `lib/services/api_config.dart`:
- Android emulator → `10.0.2.2` is used automatically (already default).
- iOS simulator / web → `127.0.0.1` is used automatically.
- Physical device → set `useLanIp = true` and update `_lanIp` to your
  computer's LAN IP (same WiFi as the phone). Make sure `php artisan serve`
  is bound to `0.0.0.0`, e.g. `php artisan serve --host=0.0.0.0`.

## 2. Missing platform folders
The project has no `android/` or `ios/` directories yet (Flutter SDK isn't
available in this environment to generate them). Before building/running on
a device, run from the project root:

```
flutter create .
```

This regenerates the platform folders without touching your `lib/` code.

## 3. Camera / photo permissions (image_picker, camera)
After running `flutter create .`, add these permissions:

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
```

**iOS** — `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Flaschey needs camera access to take Trink photos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Flaschey needs photo library access to attach photos.</string>
```

## 4. Static analysis
`flutter analyze` / `dart analyze` could not be run in this sandbox (Flutter
SDK not installed). All edited files were reviewed manually against the
model/service signatures for type correctness. Run `flutter analyze` locally
after `flutter pub get` to catch anything missed.

## 5. Dead code to consider removing
These widgets are defined but no longer referenced anywhere:
- `lib/screens/home/widgets/trink_post_card.dart` (`TrinkPostCard`)
- `lib/screens/tumbler/tumbler_gallery_screen.dart` (`TumblerGalleryScreen`)

Both appear to be superseded by the rewritten home feed and profile/tumbler
screens. Safe to delete if you confirm nothing else routes to them.

## 6. Chat pagination
`ChatScreen` loads the latest 40 messages on open and supports loading older
pages by scrolling to the top ("Pull up to load earlier messages").
