# Digital Clock (Flutter, Android)

A full-screen, landscape-only digital clock app designed as a bedside/desk
clock. Built with clean, layered architecture (models / services /
providers / screens / widgets).

## Features

- **Immersive full-screen**: hides the status bar and navigation bar
  automatically (`SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)`),
  re-applied automatically on app resume.
- **Landscape-only**: locked via both `SystemChrome.setPreferredOrientations`
  and `android:screenOrientation="sensorLandscape"` in the manifest.
- **Screen always on**: uses `wakelock_plus` to prevent the screen from
  sleeping while the app is running.
- **Large digital clock**: hours, minutes, seconds, day/date, AM/PM
  indicator (12-hour mode), and live battery percentage. Updates every
  second, aligned to the real clock so ticks never feel delayed.
- **Settings screen**: font size slider, predefined + custom color picker
  for both clock color and background color, and a 12h/24h toggle. All
  choices are saved locally with `shared_preferences` and restored on next
  launch.
- **Swipe-to-adjust brightness**: swipe up/down anywhere on the clock
  screen to raise/lower screen brightness in real time, with a small
  fading indicator. A single tap briefly reveals a settings (gear) button
  in the corner so brightness swipes never accidentally open settings.

## Project structure

```
lib/
  core/constants/app_colors.dart      # predefined color palettes
  models/clock_settings.dart          # ClockSettings data model
  services/settings_service.dart      # SharedPreferences persistence
  services/battery_service.dart       # battery level stream
  providers/settings_provider.dart    # ChangeNotifier app state
  screens/clock_screen.dart           # main full-screen clock
  screens/settings_screen.dart        # customization screen
  widgets/digital_clock_display.dart  # time/date/AM-PM/battery UI
  widgets/brightness_gesture_layer.dart # swipe-to-adjust brightness
  widgets/color_option_row.dart       # palette + custom color picker
  main.dart                           # app entry point / system setup
```

## Getting started

1. Install the Flutter SDK (stable channel) if you haven't already:
   https://docs.flutter.dev/get-started/install

2. From this project folder, fetch dependencies:
   ```bash
   flutter pub get
   ```

3. If any Android platform files are missing for your Flutter/Gradle
   version (e.g. app icons, Gradle wrapper jar), run:
   ```bash
   flutter create --platforms=android .
   ```
   This regenerates only the missing platform scaffolding without
   touching your `lib/` code.

4. Connect an Android device or start an emulator, then run:
   ```bash
   flutter run
   ```

5. To build a release APK:
   ```bash
   flutter build apk --release
   ```

## Notes

- **Exiting the app**: the system back gesture/button and recents screen
  still work normally — immersive mode only hides the bars, it doesn't
  block navigation. The user can always swipe from a screen edge to
  temporarily reveal the system bars as well.
- **Battery permission**: `battery_plus` does not require any special
  runtime permission on Android.
- **Brightness permission**: on some OEM Android builds, changing *system*
  brightness (outside your own app) requires the
  `WRITE_SETTINGS` permission; this app only adjusts the brightness of its
  own window via `screen_brightness`, which does not need that permission.
- Package name / applicationId defaults to `com.example.digital_clock` —
  change it in `android/app/build.gradle` and the Kotlin package path if
  you plan to publish this app.
