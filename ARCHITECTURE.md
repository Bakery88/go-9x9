# Architecture

This file reflects the **current** state of the system. Update it after structural changes. For history of decisions, see `DECISIONS.md`.

> **Note:** This is the bootstrap template. Each repo's `ARCHITECTURE.md` will be filled in during Phase 1 by the Tech Lead agent once scaffolding is complete.

---

## System overview

_(populated per repo; describes the top-level structure of this specific game)_

## Module map

```
src/
  game/        # Pure game logic. No DOM, no Phaser imports.
  scenes/      # Phaser scenes. Render + input only.
  ui/          # Menus, dialogs, overlays.
  bot/         # AI opponent (chess only; stub interface in go-9x9)
  index.ts     # Entry point
tests/
  unit/        # Vitest unit tests, mirror src/game/
  e2e/         # Playwright E2E tests
```

## Boundaries

- `src/game/` is pure: deterministic, no side effects, no I/O. Fully testable in Vitest with no DOM.
- `src/scenes/` calls into `src/game/` via its public API only. Never reads or mutates internals.
- `src/bot/` (where present) implements `BotInterface` and is hot-swappable.

## Public API of the rule engine

_(populated per repo)_

## State diagram

_(populated per repo)_

## Asset inventory

_(populated per repo)_
