# Architectural Decisions

Append-only log. Each entry has a date, a decision, the alternatives considered, and the reasoning. Never edit prior entries — supersede them with new ones.

---

## D-001 — Stack: TypeScript + Vite + Phaser 3

**Date:** 2026-05-09
**Decision:** TypeScript (strict), Vite as build tool, Phaser 3 as the 2D framework.
**Alternatives considered:**

- Vanilla Canvas + TS (less framework lock-in but more glue code)
- Godot HTML5 export (better for human devs, friction with AI agents per community reports)
- Three.js (overkill, 3D)
- Rosebud / SEELE / Nilo text-to-game (abstraction layer fights rule precision)
  **Reasoning:** Phaser has built-in Arcade physics for Breakout, large training corpus so AI generates idiomatic code, MIT license, ~1.2 MB minified, 98% browser compatibility. Same stack across all three games means subagents share patterns.

---

## D-002 — Three separate repos, sequential builds

**Date:** 2026-05-09
**Decision:** Each game gets its own repo. Build order: Breakout → Chess → Go. No monorepo.
**Alternatives considered:** Monorepo with three packages + shared menu.
**Reasoning:** Owner preference. Sequential build means worktree parallelism is per-repo (between specialists working on the same game), not cross-repo.

---

## D-003 — Environment: WSL2 on Windows

**Date:** 2026-05-09
**Decision:** All Claude Code work runs in WSL2 (Ubuntu) on the owner's Windows machine.
**Alternatives considered:** Windows native.
**Reasoning:** Path issues, sandboxing gaps, and slower file ops on Windows native with Claude Code. WSL2 eliminates these without changing the host machine.

---

## D-004 — Test stack: Vitest + Playwright

**Date:** 2026-05-09
**Decision:** Vitest for unit tests (rule engines, pure functions). Playwright headless for E2E (full game flows).
**Alternatives considered:** Jest only, no testing.
**Reasoning:** Production target with real users. Rule engines (chess legality, Go ko, capture, scoring) demand high coverage. Vitest is fast and Vite-native; Playwright catches integration regressions cheaply.

---

## D-005 — Hard quality gate

**Date:** 2026-05-09
**Decision:** Pre-commit (lint/format/typecheck), pre-push (Vitest), PR merge (Playwright + code-review subagent + Conventional Commits + `Agent:` trailer). Hard enforcement, no override path except orchestrator-logged exceptions.
**Alternatives considered:** No gates, soft gates, gates only on rule engines.
**Reasoning:** Async review + production users + no deadline. Without a gate, regressions sit in `main` until a human happens to look. The gate is automated and free.

---

## D-006 — Shared state via markdown files

**Date:** 2026-05-09
**Decision:** `DECISIONS.md`, `ARCHITECTURE.md`, `AGENTS.md`, `CLAUDE.md` in each repo. No external MCP server.
**Alternatives considered:** MCP filesystem server, MCP + Notion.
**Reasoning:** Agents read files, repos travel with their own context, no extra service to maintain.

---

## D-007 — Breakout scope: classic single-screen

**Date:** 2026-05-09
**Decision:** One screen. Paddle, ball, brick wall, lives, score. No levels, no power-ups, no persistence.
**Reasoning:** Tightest possible scope. Validates the team template and gate before harder games.

---

## D-008 — Chess scope: standard rules + Stockfish lite WASM

**Date:** 2026-05-09
**Decision:** Standard chess only (no Chess960, no puzzles). `chess.js` for rule logic. `stockfish.js` lite single-threaded WASM (~7 MB) in a Web Worker. Difficulty mapped via UCI `skill level` (0–20) and `depth`.
**Alternatives considered:** Multi-threaded Stockfish (requires COOP/COEP headers, 100+ MB).
**Reasoning:** Lite is plenty strong for 99% of users, no header config needed, much smaller asset weight. Standard-only keeps scope tight.

---

## D-009 — Go scope: 9×9 only, Japanese scoring, two-player v1

**Date:** 2026-05-09
**Decision:** 9×9 board. Japanese (territory) scoring with manual dead-stone marking UI requiring both-player confirmation. Two-player local only in v1.
**Alternatives considered:**

- Chinese scoring (simpler, more deterministic — rejected because Japanese is more familiar to most learners)
- 13×13 and 19×19 boards (rejected for v1 scope)
- Embedded KataGo / heuristic bot (deferred — owner will build own bot later)
  **Reasoning:** Smallest viable Go that real users would recognize. 9×9 keeps games short and rule edge cases manageable. `BotInterface` seam reserved for future bot.

---

## D-010 — Hosting deferred to Phase 4

**Date:** 2026-05-09
**Decision:** No deploy infra (Caddyfile, systemd, deploy scripts) until games are production-ready. CI runs tests on PR but does not deploy.
**Reasoning:** Owner preference. Deploy configs written before final build artifacts tend to mismatch. Defer until games exist.

---

## D-011 — Infra boundary: agents write, humans execute

**Date:** 2026-05-09
**Decision:** When Phase 4 starts, agents write Caddyfiles, systemd units, deploy shell scripts, and `DEPLOYMENT.md`. Owner executes all production-touching steps (SSH, DNS, TLS first run, sudo on production). Agents never hold production credentials.
**Reasoning:** Standard operational security. Agents on a dev machine should not have production access.
