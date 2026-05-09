# Bakery88 Games — Bootstrap Kit

Configures a Claude Code agent team for one of three game repos (`breakout`, `chess`, `go-9x9`). Drop it into a fresh empty repo, run `scripts/bootstrap.sh`, open in VS Code, and the repo is ready for the tech-lead agent to start building.

## What's in here

```
README.md                    # this file
CLAUDE.md                    # project memory (Claude reads on session start)
AGENTS.md                    # team template documentation
DECISIONS.md                 # architectural decision log (seeded from the interview)
ARCHITECTURE.md              # current system state (template, populated per repo)
PHASE-0-CHECKLIST.md         # human runbook for environment setup (VS Code + WSL2)
.vscode/
  extensions.json            # recommended extensions, auto-prompted on open
  settings.json              # format-on-save, ESLint, terminal defaults
  launch.json                # debug configs (Chrome, Vitest)
  tasks.json                 # one-click dev / build / gate / claude
scripts/
  bootstrap.sh               # per-repo setup script
.claude/
  agents/
    tech-lead.md             # orchestrator; plans + integrates
    game-logic.md            # pure rule engines
    rendering.md             # Phaser scenes + input
    ai-opponent.md           # Stockfish (chess only)
    qa-test.md               # Vitest + Playwright + gate
    ux-polish.md             # menus, mobile, a11y
    code-review.md           # required reviewer for the gate
```

## Workflow at a glance

You stay in **Windows + VS Code**. VS Code transparently runs everything inside WSL2 in the background — Claude Code, npm, git, tests, dev server. You never have to live in the Ubuntu terminal.

1. **First time only:** complete `PHASE-0-CHECKLIST.md` (WSL2, VS Code + WSL extension, Node, SSH, Claude Code).
2. **Per repo:** extract this kit, run `bash scripts/bootstrap.sh`, commit, push.
3. **Start building:** `code ~/bakery88/<repo>` to open in VS Code, run `claude` in the integrated terminal, prompt the tech-lead agent.

## How the team works

- **tech-lead** plans and integrates. Doesn't write feature code.
- **game-logic** writes pure rule engines (no Phaser, no DOM).
- **rendering** writes Phaser scenes and input handlers.
- **ai-opponent** wires Stockfish (chess repo only).
- **qa-test** owns Vitest, Playwright, and the gate.
- **ux-polish** finalizes menus, mobile, accessibility.
- **code-review** is the required reviewer; blocks merges with issues.

## VS Code integration

Once you `code ~/bakery88/<repo>`:

- File tree, editor, terminal, git, and tests all live in one window
- Format-on-save with Prettier; ESLint auto-fix on save
- Recommended extensions auto-prompt: WSL, ESLint, Prettier, Playwright, Vitest, GitLens, Claude Code
- Tasks pre-wired (`Ctrl+Shift+P` → `Tasks: Run Task`):
  - **vite: dev** — start the dev server
  - **gate (full)** — run lint + format + typecheck + Vitest in one go
  - **test: e2e** — run Playwright
  - **claude code** — launch the agent
- Debug configs ready (`F5`):
  - Launch Chrome against the dev server with source maps
  - Step-debug the current Vitest file or the whole suite

## The gate (hard enforcement)

| Stage      | Runs                      | Checks                                                  |
| ---------- | ------------------------- | ------------------------------------------------------- |
| Pre-commit | local hook                | lint, format, typecheck                                 |
| Pre-push   | local hook                | Vitest unit suite                                       |
| PR merge   | CI + code-review subagent | Playwright E2E, Conventional Commits, `Agent:` trailers |

Failures block merge. Exceptions go through the tech-lead and are logged in `DECISIONS.md`.

## What gets built

| Repo       | Scope                                               | AI Opponent                      |
| ---------- | --------------------------------------------------- | -------------------------------- |
| `breakout` | Single-screen classic                               | none                             |
| `chess`    | Standard rules only                                 | Stockfish lite WASM              |
| `go-9x9`   | 9×9 board, Japanese scoring with dead-stone marking | none in v1 (interface stub only) |

Hosting is deferred to Phase 4. CI runs tests on PRs but does not deploy.

## Boundaries (what agents do NOT do)

- No SSH to any production server
- No DNS, registrar, or TLS operations
- No GitHub repo creation, deletion, or settings changes
- No `sudo` outside the dev environment
- No force-pushes (blocked by alias and per-repo config)
- No production deploys (humans run agent-written deploy scripts later)

This matches D-011 in `DECISIONS.md`.
