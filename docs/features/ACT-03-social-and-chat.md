# ACT-03 Social & chat

**Status** — Planned (Phases 4–5) · [feature matrix](../product/FEATURE_MATRIX.md)

## Outcome and scope

- Available whenever another character is in the **same room**.
- Takes `15 min`.
- Effect: Actor `mood +10`, and **mutual relationship increase for both characters** (clamped `-100..100`).
- **Cooldown:** `1 game hour` (60 minutes) per character pair prevents spamming.
- At `mood == 0`, relationship gain is **halved** per [SIM-02](SIM-02-needs-and-failures.md).

## Open default

- Confirm whether both characters gain the **actor's** `charm`, or each gains the other's `charm`.

## Acceptance examples

- AC1 — Chatting increases `rel[A][B]` and `rel[B][A]` together and blocks a repeat chat between the same pair for 60 game minutes.
- AC2 — Chatting with a third character in the same room is still allowed during the first pair's cooldown.
