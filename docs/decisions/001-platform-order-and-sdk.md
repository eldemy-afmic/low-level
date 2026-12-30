# 001 Platform order and Linux SDK workflow

- **State** — Accepted
- **Affected features** — [CAM-01](../features/CAM-01-camera-and-zoom.md), [UI-01](../features/UI-01-hud-and-action-bar.md), [SAV-01](../features/SAV-01-save-slots-and-autosave.md)
- **Owner decision** — 2026-12-30

## Context

The original brief targeted Android first. Development and the Flutter SDK are now on **Linux**, and Android Studio is not currently installed.

## Options

| Option | Benefits | Costs and risks |
| --- | --- | --- |
| Android first | Matches original mobile target | Requires Android Studio/SDK setup immediately |
| **Linux & Windows first, Android later** | Immediate testing on existing Linux SDK; no Android Studio needed yet | Must guard touch sizes, `SafeArea` and pinch zoom early so Android stays easy |

## Decision and consequences

Target **Linux and Windows first**, keeping Android architecture constraints in place (landscape viewport, 44–48px touch targets, `SafeArea`, unified zoom controller). Code/docs are authored and built on the Linux machine (`/home/admins/afmic-apps/tmp/low-level`, Flutter 3.50.4 / Dart 3.14.4); `flutter analyze`, `flutter test` and runtime verification run on Linux (with Windows and Android later).
