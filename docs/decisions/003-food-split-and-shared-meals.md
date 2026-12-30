# 003 Food split: personal snacks/drinks and shared meals

- **State** — Accepted
- **Affected features** — [ACT-01](../features/ACT-01-core-actions.md), [ACT-02](../features/ACT-02-shared-meals-and-snacks.md), [NPC-01](../features/NPC-01-ai-state-machine.md)
- **Owner decision** — 2026-12-30

## Context

The initial brief used a single per-character `food` integer. The owner refined the life-sim fantasy so housemates share daily meals like a real household while still keeping personal snacks and drinks.

## Decision and consequences

Split food into two systems:
1. **Personal inventory:** Snacks and drinks bought at the shop and owned individually by each character.
2. **Three daily shared main meals:** Served at **09:00 AM**, **02:30 PM** and **07:00 PM**. Groceries are free/automatic, fetched from outside the house **30 minutes prior** by a **rotating character each day**. Everyone should eat together; anyone blocked by an important task receives a **plated portion** to eat upon return.

This replaces the original brief's single `food` counter in `CharacterState` with `inventory` (personal snacks/drinks) plus `SharedMealState`.
