# Phase 0 — Bootstrap Checklist (VS Code + WSL2 workflow)

You stay in Windows. VS Code transparently runs everything inside WSL2 in the background. You never have to live in the Ubuntu terminal — VS Code is your only interface after initial setup.

Estimated time: 30–45 minutes the first time.

---

## 1. Install WSL2 + Ubuntu (one-time, in PowerShell)

Open **PowerShell as Administrator** (right-click Start → "Terminal (Admin)").

```powershell
wsl --install -d Ubuntu
```

Reboot when Windows asks. After reboot, Ubuntu launches automatically for first-time setup. Set:

- A **Linux username** (lowercase, no spaces — e.g. `bakery`)
- A **Linux password** (used for `sudo`; doesn't have to match Windows)

Once at the Linux prompt, you can close that window. From here on, VS Code drives WSL.

## 2. Install VS Code on Windows

Download from https://code.visualstudio.com (System Installer, 64-bit). During install, tick:

- "Add to PATH"
- "Register Code as an editor for supported file types"

## 3. Install the WSL extension

Open VS Code. Click **Extensions** in the left sidebar (`Ctrl+Shift+X`) and install:

- **WSL** by Microsoft (the critical one)

The other extensions (ESLint, Prettier, Playwright, Vitest, GitLens, Claude Code) are recommended automatically by the kit's `.vscode/extensions.json` once you open a project — VS Code will prompt you to install them.

## 4. Connect VS Code to WSL2

In VS Code, press `Ctrl+Shift+P` to open the command palette. Type:

```
WSL: Connect to WSL
```

Hit Enter. VS Code reopens in a new window. Look at the bottom-left — you should see a green **"WSL: Ubuntu"** badge. Every terminal you open here is now a Linux Bash shell.

Open a terminal inside this VS Code window: `Ctrl+\`` (Ctrl + backtick) or **Terminal → New Terminal**.

Everything below runs in that terminal.

## 5. Install build tools, Node.js, git config, SSH key

Paste this entire block into the VS Code WSL terminal. It'll prompt for your Linux password (the one from Step 1) when it hits `sudo`:

```bash
sudo apt-get update && sudo apt-get upgrade -y
sudo apt-get install -y git build-essential curl ca-certificates

# Node.js LTS
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt-get install -y nodejs
node --version

# Git identity (edit the email)
git config --global user.name "Bakery88"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global push.default current
git config --global alias.pushf '!echo "force-push blocked. If you really mean it: git push --force-with-lease"; false'

# SSH key for GitHub
ssh-keygen -t ed25519 -C "bakery88@github" -f ~/.ssh/id_ed25519 -N ""
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Auto-start ssh-agent in future shells
cat >> ~/.bashrc <<'EOF'

if [ -z "$SSH_AUTH_SOCK" ]; then
   eval "$(ssh-agent -s)" > /dev/null
   ssh-add ~/.ssh/id_ed25519 2>/dev/null
fi
EOF

# Print the public key so you can copy it
echo ""
echo "=== Copy this public key into GitHub ==="
cat ~/.ssh/id_ed25519.pub
echo "========================================"
```

## 6. Register the SSH key with GitHub

Copy the entire `ssh-ed25519 ...` line from the terminal output.

In your Windows browser:

1. Go to https://github.com/settings/keys
2. **New SSH key**
3. **Title:** `Bakery88 WSL2 dev`
4. **Key type:** Authentication Key
5. Paste the key, click **Add SSH key**

Verify in the VS Code terminal:

```bash
ssh -T git@github.com
```

First time it asks to confirm GitHub's fingerprint — type `yes`. Expected response:

```
Hi Bakery88! You've successfully authenticated, but GitHub does not provide shell access.
```

The "does not provide shell access" line is normal.

## 7. Install Claude Code CLI

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```

Authenticate with your Pro/Max subscription:

```bash
claude
```

This opens your Windows browser automatically (VS Code's WSL extension forwards the URL). Sign in with the Anthropic account that has your Pro/Max sub. When the browser confirms success, return to the terminal — Claude Code is authenticated. Type `/exit` for now.

## 8. Get the bootstrap kit into WSL2

The kit (`bakery88-bootstrap-kit.tar.gz`) is in your Windows Downloads folder. From the VS Code WSL terminal:

```bash
# Find your Windows username
ls /mnt/c/Users/

# Copy the kit (replace YourWindowsUser with what you saw above)
cp /mnt/c/Users/YourWindowsUser/Downloads/bakery88-bootstrap-kit.tar.gz ~/

ls -la ~/bakery88-bootstrap-kit.tar.gz
```

## 9. Clone the three repos

```bash
mkdir -p ~/bakery88 && cd ~/bakery88

for repo in breakout chess go-9x9; do
  git clone git@github.com:Bakery88/$repo.git
done

# Per-repo safety: refuse non-fast-forward receives
for repo in breakout chess go-9x9; do
  cd ~/bakery88/$repo
  git config receive.denyNonFastForwards true
done
```

## 10. Bootstrap each repo

```bash
for repo in breakout chess go-9x9; do
  cd ~/bakery88/$repo
  tar xzf ~/bakery88-bootstrap-kit.tar.gz
  bash scripts/bootstrap.sh
  git add .
  git commit -m "chore: bootstrap repo with team template

Agent: human"
  git push origin main
done
```

The blank line between subject and `Agent: human` matters — the commit-msg hook checks for it.

If a commit fails because the hook complains, the message is malformed. Re-run with the exact format:

```bash
git commit -m "chore: bootstrap repo with team template

Agent: human"
```

## 11. Open Breakout in VS Code

From the VS Code WSL terminal:

```bash
code ~/bakery88/breakout
```

A new VS Code window opens with the Breakout repo as the workspace, still in WSL mode (green "WSL: Ubuntu" badge bottom-left).

VS Code will prompt: **"This workspace has extension recommendations."** Click **Install All**. This installs ESLint, Prettier, Playwright, Vitest, GitLens, and Claude Code extensions inside the WSL environment.

You'll see:

- File tree on the left
- Editor in the middle
- Terminal at the bottom (`Ctrl+\``)

## 12. Launch the agent

In the VS Code terminal (inside the breakout workspace):

```bash
claude
```

Paste this kickoff prompt:

> Read CLAUDE.md, AGENTS.md, and DECISIONS.md in this repo. Then invoke the tech-lead agent to start Phase 1: scaffold the Breakout game on top of the existing bootstrap (Vite + Phaser + TypeScript + Vitest + Playwright are already set up). Plan the work, delegate to the rendering and game-logic specialists, and respect all gates. Do not touch the chess or go-9x9 repos.

The agent runs. You can:

- Watch the terminal as it works
- See files appear in the file tree on the left
- Open files in the editor to inspect what the agent wrote
- Open a second terminal split (`Ctrl+Shift+5`) and run `npm run dev` to see the game in your Windows browser at `http://localhost:5173`
- Run the gate from VS Code's task runner: `Ctrl+Shift+P` → `Tasks: Run Task` → `gate (full)`

## Daily workflow after Phase 0

1. Open VS Code on Windows
2. **File → Open Recent** → pick `~/bakery88/breakout` (it'll show `[WSL: Ubuntu]`)
3. Open a terminal: `Ctrl+\``
4. Run `claude`
5. Work happens

You never open Ubuntu directly. VS Code is the only window in front of you.

## What's been done

- WSL2 + Ubuntu installed
- VS Code installed with WSL extension
- Node, git, Claude Code installed inside WSL
- SSH key registered with GitHub
- Three repos cloned, bootstrap kit applied, initial commit pushed
- Force-push guards in place
- VS Code workspace configured with format-on-save, ESLint, recommended extensions

## What's intentionally NOT done

- VPS provisioning (Phase 4)
- Domain registration (Phase 4)
- Deploy scripts (Phase 4)
- Phase 1 Breakout work — the agent does it

## What Claude can do once Phase 0 is complete

Because SSH is loaded by your shell, Claude (running as you in WSL2) inherits it and can:

- `git clone`, `pull`, `push`, `fetch` — all over SSH, no further auth
- Create branches, commit, push them
- Open PRs (by visiting the URL git prints after a push)

It cannot:

- Create or delete repos
- Change repo settings, visibility, or branch protections
- Force-push (the alias and per-repo config block it)

This matches D-011 in `DECISIONS.md`: agents write code and configs, humans handle administrative actions.

## Troubleshooting

**`wsl --install` says "command not found"** — your Windows is older than build 19041. Run Windows Update, then retry.

**VS Code doesn't show "WSL: Ubuntu" badge** — the WSL extension isn't installed or VS Code isn't connected. `Ctrl+Shift+P` → `WSL: Connect to WSL`.

**`git clone` hangs or asks for a password** — SSH key isn't loaded. In the terminal: `ssh-add -l`. If empty: `ssh-add ~/.ssh/id_ed25519`.

**Commit hook rejects your bootstrap commit** — the message is malformed. Three lines exactly: subject, blank line, `Agent: human`. No leading `>` or quote characters.

**`claude` browser auth doesn't return to terminal** — close all browser tabs, retry. VS Code's WSL extension forwards `xdg-open` to Windows; if Windows has a stale OAuth session in Edge/Chrome it can hang.

**`code` command not found in WSL terminal** — VS Code's PATH integration didn't install. From PowerShell on Windows: `code --install-extension ms-vscode-remote.remote-wsl`. Then reopen VS Code.

**Dev server runs but browser can't reach `localhost:5173`** — should "just work" with WSL2 (Microsoft auto-forwards `localhost`). If not: in VS Code, switch to the **Ports** panel (next to Terminal) and forward 5173 manually.
