# ACT-03 Social & chat

**Status** — Planned (Phases 4–5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

- Available whenever another character is in the **same room**.
- Takes `15 min`.
- Effect: Actor `mood +10`, and **mutual relationship increase for both characters** (clamped `-100..100`).
- **Cooldown:** `1 game hour` (60 minutes) per character pair prevents spamming.
- At `mood == 0`, relationship gain is **halved** per [SIM-02](SIM-02-needs-and-failures.md).

## Confirmed rule

- Both characters gain the **actor's `charm`** (halved if actor `mood == 0`).
- Tapping an NPC opens a **distinct scalloped social cloud popup** above them with their name, relationship score, and `دردش` button (or cooldown timer).

## Acceptance examples

- AC1 — Chatting increases `rel[A][B]` and `rel[B][A]` together and blocks a repeat chat between the same pair for 60 game minutes.
- AC2 — Chatting with a third character in the same room is still allowed during the first pair's cooldown.
