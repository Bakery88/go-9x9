# Project Memory — Bakery88 Games

This file is read by Claude Code at the start of every session in this repo. Keep it current.

## Owner

- GitHub: github.com/Bakery88
- Three repos in this project: `breakout`, `chess`, `go-9x9`
- Each repo uses the same team template and stack.

## Stack (locked)

- **Language:** TypeScript (strict mode)
- **Build:** Vite
- **Game framework:** Phaser 3
- **Tests:** Vitest (unit) + Playwright (E2E, headless)
- **Lint/format:** ESLint + Prettier
- **Hooks:** simple-git-hooks (lighter than Husky)
- **CI:** GitHub Actions (test on PR, no deploy yet)
- **Hosting:** deferred to Phase 4 — do not write deploy configs yet

## Per-repo scope

- **breakout:** classic single-screen Breakout. No levels. No power-ups. Phaser Arcade physics.
- **chess:** standard chess only. `chess.js` for rules. `stockfish.js` lite WASM in a Web Worker for AI. Difficulty selector maps to UCI skill level + search depth.
- **go-9x9:** 9×9 board only. Japanese (territory) scoring with manual dead-stone marking UI. Two-player local only in v1. Reserve a `BotInterface` seam for future AI; do not implement a bot.

## Quality gates (hard enforcement)

- Pre-commit: ESLint + Prettier + tsc --noEmit
- Pre-push: Vitest unit suite must pass
- PR merge: Playwright E2E green + code-review subagent approval
- Conventional Commits enforced (`feat:`, `fix:`, `test:`, `chore:`, `refactor:`, `docs:`)
- Every commit includes an `Agent:` trailer naming the subagent role that produced it

## Shared state

- `DECISIONS.md` — locked architectural decisions; agents append, never rewrite history
- `ARCHITECTURE.md` — current system state; updated after structural changes
- `AGENTS.md` — team template; do not modify without the orchestrator's approval
- `.claude/agents/*.md` — subagent definitions (Claude Code reads these automatically)

## Workflow

- Main agent (Tech Lead / Orchestrator) plans and integrates
- Specialists work in `git worktree` branches when tasks parallelize cleanly
- All work merges through PR, even for solo agents — the gate runs on PR
- Async human review at milestones; no waiting on human between agent steps unless gate fails

## Dev environment

- Human works in VS Code on Windows with the WSL extension; everything runs inside WSL2 (Ubuntu)
- VS Code tasks are pre-wired (see `.vscode/tasks.json`): `vite: dev`, `gate (full)`, `test: e2e`, `claude code`
- Launch configs ready: Chrome debugger against dev server, Vitest debug
- Format-on-save with Prettier; ESLint auto-fix on save
- Agents respect this: don't fight the formatter, don't introduce config that breaks VS Code's Prettier/ESLint integration

## Boundaries (what agents do NOT do)

- No SSH to any production server
- No DNS, domain, or registrar operations
- No `sudo` outside the dev container/WSL2
- No GitHub repo creation, deletion, or settings changes
- No real TLS certificates
- No deployment to production (Phase 4 will write scripts; humans run them)

## Phase

- Current: Phase 0 (bootstrap) → Phase 1 (Breakout)
- Order: Breakout → Chess → Go (sequential, one repo at a time)
