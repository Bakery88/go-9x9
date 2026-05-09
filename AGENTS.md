# Team Template

This template is instantiated in each of the three repos. The same six roles, same protocols, same gate. Per-game adjustments are noted inline.

## Roster

| Role                            | Active in  | Primary responsibility                   |
| ------------------------------- | ---------- | ---------------------------------------- |
| Tech Lead / Orchestrator        | All three  | Plan, split work, integrate, own `main`  |
| Game Logic Specialist           | All three  | Pure rule engine, no rendering           |
| Frontend / Rendering Specialist | All three  | Phaser scenes, sprites, input            |
| AI Opponent Specialist          | Chess only | Stockfish wiring, Web Worker, difficulty |
| QA / Test Engineer              | All three  | Vitest + Playwright; owns the gate       |
| UI/UX Polish Specialist         | All three  | Menus, mobile, a11y, end-game flows      |

## Operating principles

1. **Separation of concerns is hard.** Game Logic must never import from Phaser. Rendering must never mutate game state directly — only via the logic API.
2. **Tests before merge.** No exceptions. The QA agent's approval is part of the gate.
3. **One agent owns each commit.** Commits include the `Agent:` trailer. Mixed-role commits are rejected.
4. **Worktrees for parallel work.** When two specialists work simultaneously, they work in separate worktree branches off `main`, then PR back.
5. **Decisions are append-only.** New architectural choice → append to `DECISIONS.md`. Reversal → new entry citing the prior one. Never edit historical entries.
6. **The orchestrator does not write code.** It plans, delegates, integrates, and resolves conflicts.

## Communication protocol

Agents communicate through the codebase and three artifacts:

- **`DECISIONS.md`** — for choices that affect multiple agents
- **`ARCHITECTURE.md`** — for current state of the system
- **PR descriptions** — for handoffs between agents within a single feature

Direct agent-to-agent chatter is not a thing. If two agents need to coordinate on a single feature, the orchestrator splits the feature into separately-mergeable tasks.

## Gate (enforced by hooks + CI)

Pre-commit (local, fast):

- ESLint clean
- Prettier formatted
- `tsc --noEmit` passes

Pre-push (local, slower):

- Vitest unit suite green

PR merge (CI + review):

- Playwright E2E green
- Code-review subagent approval comment
- Conventional Commits format on all commits in the PR
- `Agent:` trailer present on every commit

Failures block the merge. The orchestrator is the only role that can request a gate exception, and exceptions are logged in `DECISIONS.md`.

## Per-game roster adjustments

**breakout:** AI Opponent specialist not instantiated. Game Logic specialist handles collision response.

**chess:** AI Opponent specialist owns Stockfish integration end-to-end (worker setup, UCI protocol, difficulty mapping, move communication).

**go-9x9:** AI Opponent specialist not instantiated in v1. Game Logic specialist defines a `BotInterface` (`getMove(state): Promise<Move>`) and a `RandomBot` stub for testing the seam, but no real bot ships.
