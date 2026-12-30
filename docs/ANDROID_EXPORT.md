# ECHOES OF THE ABYSS — Android Export & Installation Guide

## Prerequisites Verified in Environment
- **Godot**: `4.4.1.stable.official` (`/home/antigravity/tools/godot`)
- **Android Export Templates**: Installed at `~/.local/share/godot/export_templates/4.4.1.stable/`
- **JDK**: OpenJDK 21 (`JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64`)
- **Android SDK**: `/opt/android-sdk` (Build-Tools 33.0.2 / 34.0.0 / 35.0.0, Platforms API 34 / 35 / 36)
- **Debug Keystore**: `~/.android/debug.keystore`

## Export APK (Debug / Sideloadable)
```bash
/home/antigravity/tools/godot --headless --path /home/antigravity/echoes_of_the_abyss \
  --export-debug "Android APK" builds/android/echoes_of_the_abyss.apk
```

## Export Release AAB (Google Play)
1. Generate your release keystore:
   ```bash
   keytool -genkey -v -keystore release.keystore -alias echoes_release \
     -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Fill in `keystore/release`, `keystore/release_user`, and `keystore/release_password` under `[preset.1.options]` in `export_presets.cfg`.
3. Install the Godot Android Gradle build template via Project → Install Android Build Template (using `android_source.zip`), then export:
   ```bash
   /home/antigravity/tools/godot --headless --path /home/antigravity/echoes_of_the_abyss \
     --export-release "Android AAB Release" builds/android/echoes_of_the_abyss.aab
   ```

## Install APK on an Android Device
```bash
adb install -r builds/android/echoes_of_the_abyss.apk
```
Or copy `echoes_of_the_abyss.apk` to your Android device and open it (allow "Install unknown apps").

## Android-First Features
- Offline-only (`INTERNET` permission disabled)
- Sensor Landscape immersive fullscreen mode
- Multitouch virtual analog joystick + customizable action buttons (size, opacity, vertical offset)
- Optional Bluetooth controller support
- Safe pause/resume auto-save & Android Back button handling
