# Feature matrix

This is the product backlog. **Planned** means agreed project direction for one of the 8 build phases. It does not authorize starting implementation before the owner approves that phase. **Confirm** marks minor details still awaiting owner confirmation. For actual delivery state see [progress](../planning/PROGRESS.md).

| ID | Scope | Phase | Status | Planned capabilities |
| --- | --- | --- | --- | --- |
| CHR-01 | [Characters & selection](../features/CHR-01-characters-and-selection.md) | 4 | Planned | Data-driven Omar, Sara and Ali with traits (Work, Charm, Stealth), stats, relationships and 3-card character select screen with portraits/slots. |
| WLD-01 | [House & rooms](../features/WLD-01-house-and-rooms.md) | 1–2 | Planned | Two-floor cutaway shared house: ground floor (Kitchen, Living Room with shared dining table), upper floor (3 separate bedrooms for Omar, Sara, Ali), doors and stairs. |
| WLD-02 | [Exterior scenes](../features/WLD-02-exterior-scenes.md) | 5 | Planned | Additional side-view scenes: Street, Shop and Office connected to the house, with scene transitions and invisible data-defined hotspots. |
| NAV-01 | [Pathfinding & movement](../features/NAV-01-pathfinding-and-movement.md) | 1–2 | Planned | Waypoint graph, shortest-path routing across rooms/doors/stairs, horizontal floor walking, click/tap hotspot auto-walk and highlight action to confirm. |
| CAM-01 | [Camera & zoom](../features/CAM-01-camera-and-zoom.md) | 1–2 | Planned | Fit entire house in landscape viewport, mouse-wheel zoom on desktop (Linux/Windows) with clamped zoom bounds; pinch-to-zoom later on Android. |
| SIM-01 | [Clock & time skips](../features/SIM-01-clock-and-time-skips.md) | 3 | Planned | Start Day 1, 06:00 AM; 12-hour AM/PM display; 1 real sec = 1 game min; action animation followed by step-by-step clock & NPC simulation. |
| SIM-02 | [Needs & failure rules](../features/SIM-02-needs-and-failures.md) | 3 | Planned | Uniform hourly drain (satiety -5, energy -4, mood -5 if satiety or energy < 20), range clamping, money >= 0, and state-specific failures (fainting, work pay penalties, mood/reputation penalties). |
| ACT-01 | [Core actions](../features/ACT-01-core-actions.md) | 3, 5 | Planned | Eat, Sleep (any hour; data-driven sleep spots), Work (energy >= 30, -14 delta + -16 drain = -30 total), Buy snack/drink at Shop. |
| ACT-02 | [Shared meals & snacks](../features/ACT-02-shared-meals-and-snacks.md) | 3, 5 | Planned | Personal snack/drink inventory per character + 3 daily free shared meals (09:00 AM, 02:30 PM, 07:00 PM) with rotating grocery fetch 30 min prior and plated leftovers for busy characters. |
| ACT-03 | [Social & chat](../features/ACT-03-social-and-chat.md) | 4–5 | Planned | Chat when in same room, mood +10, mutual relationship gain for both characters, 1 game-hour per-pair cooldown. |
| ACT-04 | [Stealing & consequences](../features/ACT-04-stealing-and-consequences.md) | 6 | Planned | Steal 50 from victim in their room; immediate interrupt & penalty if victim or third-party witness is awake in room; delayed 2-day trace event (money -100, reputation -20, victim relationship -30). |
| NPC-01 | [AI state machine](../features/NPC-01-ai-state-machine.md) | 4–6 | Planned | Routine-driven NPCs (wake, grocery fetch, meals, work, shop, relax, sleep), urgent-need overrides, theft-witness interrupts, shared action rules with player. |
| UI-01 | [HUD & action bar](../features/UI-01-hud-and-action-bar.md) | 3–5 | Planned | Flutter overlays: top bar (day, AM/PM time, money), need bars, bottom contextual action bar with highlighted/confirmed hotspot action. |
| UI-02 | [Feedback & pause](../features/UI-02-feedback-and-pause.md) | 3–6 | Planned | Speech bubbles / short toast messages for every consequence; pause menu (resume, save, return to menu). |
| SAV-01 | [Save slots & auto-save](../features/SAV-01-save-slots-and-autosave.md) | 6 | Planned | `shared_preferences` JSON persistence, separate save slot per playable character, auto-save, in-game save spot per character, saved scheduled-events list. |
| ART-01 | [Art & Rive animation](../features/ART-01-art-and-rive-animation.md) | 7 | Planned | Replace colored rectangles with approved original cartoon art, limb-cut characters and Rive rigs (`idle`, `walk`, `use`, `angry`, `surprised`). Check Rive export limits first. |
| AUD-01 | [Audio & balancing](../features/AUD-01-audio-and-balancing.md) | 8 | Planned | `flame_audio` SFX/music, economy & need tuning, full-week playtest polish. |
