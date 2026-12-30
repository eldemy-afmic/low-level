# Local setup

The Flutter SDK lives on the owner's **Linux machine**, not this Windows machine. **Android Studio is not required** until Android builds/emulation begin.

## Package identifier (confirmed)

- **Flutter `--org`:** `com.dmy.lowlevel`
- **Dart `pubspec.yaml` `name:` / `--project-name`:** `com_dmy_low_level`
- *(Note: `flutter create` combines these into `com.dmy.lowlevel.com_dmy_low_level` as the default Android `applicationId` / Linux app ID unless customized in the platform config later.)*

## Linux workstation (primary SDK machine)

Required dependencies (Ubuntu/Debian):
- **Flutter SDK** (latest stable)
- **Linux desktop build packages:** `curl`, `git`, `unzip`, `xz-utils`, `zip`, `libglu1-mesa`, `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `libstdc++-12-dev` (or current GCC C++ stdlib dev package), `liblzma-dev`
- **Display session** to launch the GUI (X11/Wayland, VNC or X11 forwarding)

Once Phase 1 source files are synced to the Linux machine, run from the project root:

```bash
flutter create --platforms=linux,windows,android --org com.dmy.lowlevel --project-name com_dmy_low_level .
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter run -d linux
```

> `flutter create .` scaffolds missing platform folders safely without overwriting existing files in `lib/` once Phase 1 is in place.

## Windows workstation

- Used currently for repository editing and documentation (project root: `c:\ELDemy\low-level`).
- Flutter is **not** currently installed/accessible here (`flutter.bat` returned `Access is denied`).
- When ready to build and run natively on Windows, install Flutter stable + Visual Studio **Desktop development with C++** workload, then run:

```powershell
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

## Android (later phase)

- Install Android Studio (or Android SDK command-line tools) + JDK only when starting Android testing.
- Connect a physical device or create a landscape emulator, then run `flutter devices` and `flutter run -d <device-id>`.
- Lock orientation to landscape (`SystemChrome.setPreferredOrientations`) and verify `SafeArea` padding and pinch-to-zoom.
