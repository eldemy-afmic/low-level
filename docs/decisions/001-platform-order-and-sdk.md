# 001 Platform order and Linux SDK workflow

- **State** — Accepted
- **Affected features** — [CAM-01](../features/CAM-01-camera-and-zoom.md), [UI-01](../features/UI-01-hud-and-action-bar.md), [SAV-01](../features/SAV-01-save-slots-and-autosave.md)
- **Owner decision** — 2026-12-30

## Context

The original brief targeted Android first. The owner's Flutter SDK is installed on a **Linux** machine (not the Windows editing machine), and Android Studio is not currently installed.

## Options

| Option | Benefits | Costs and risks |
| --- | --- | --- |
| Android first | Matches original mobile target | Requires Android Studio/SDK setup immediately |
| **Linux & Windows first, Android later** | Immediate testing on existing Linux SDK; no Android Studio needed yet | Must guard touch sizes, `SafeArea` and pinch zoom early so Android stays easy |

## Decision and consequences

Target **Linux and Windows first**, keeping Android architecture constraints in place (landscape viewport, 44–48px touch targets, `SafeArea`, unified zoom controller). Code/docs are authored in `c:\ELDemy\low-level`; builds, `flutter analyze`, `flutter test` and runtime verification run on the owner's Linux machine.
