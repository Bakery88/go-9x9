#!/usr/bin/env bash
# Per-repo bootstrap. Run once after copying the kit into a fresh repo.
# Sets up package.json, dependencies, scripts, hooks, ESLint, Prettier, Vitest, Playwright, CI.
#
# After this runs, the repo is ready for the tech-lead agent to start Phase 1.

set -euo pipefail

REPO_NAME="$(basename "$(pwd)")"
echo "Bootstrapping $REPO_NAME ..."

# -----------------------------------------------------------------------------
# 1. package.json
# -----------------------------------------------------------------------------
cat > package.json <<EOF
{
  "name": "$REPO_NAME",
  "private": true,
  "version": "0.1.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc -b && vite build",
    "preview": "vite preview",
    "lint": "eslint . --ext .ts,.tsx",
    "format": "prettier --write .",
    "format:check": "prettier --check .",
    "typecheck": "tsc --noEmit",
    "test:unit": "vitest run --coverage",
    "test:unit:watch": "vitest",
    "test:e2e": "playwright test",
    "test:e2e:ui": "playwright test --ui",
    "gate": "npm run lint && npm run format:check && npm run typecheck && npm run test:unit"
  },
  "dependencies": {
    "phaser": "^3.80.0"
  },
  "devDependencies": {
    "@playwright/test": "^1.45.0",
    "@types/node": "^22.0.0",
    "@typescript-eslint/eslint-plugin": "^8.0.0",
    "@typescript-eslint/parser": "^8.0.0",
    "@vitest/coverage-v8": "^2.0.0",
    "eslint": "^9.0.0",
    "prettier": "^3.3.0",
    "simple-git-hooks": "^2.11.0",
    "typescript": "^5.5.0",
    "vite": "^5.4.0",
    "vitest": "^2.0.0"
  },
  "simple-git-hooks": {
    "pre-commit": "npm run lint && npm run format:check && npm run typecheck",
    "pre-push": "npm run test:unit"
  }
}
EOF

# Repo-specific deps
case "$REPO_NAME" in
  chess)
    npm pkg set dependencies.chess.js="^1.0.0"
    npm pkg set dependencies.stockfish="^16.1.0"
    ;;
esac

# -----------------------------------------------------------------------------
# 2. tsconfig
# -----------------------------------------------------------------------------
cat > tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2022",
    "useDefineForClassFields": true,
    "module": "ESNext",
    "lib": ["ES2022", "DOM", "DOM.Iterable"],
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noFallthroughCasesInSwitch": true,
    "noImplicitOverride": true,
    "exactOptionalPropertyTypes": true,
    "baseUrl": ".",
    "paths": {
      "@game/*": ["src/game/*"],
      "@scenes/*": ["src/scenes/*"],
      "@ui/*": ["src/ui/*"],
      "@bot/*": ["src/bot/*"]
    }
  },
  "include": ["src", "tests"]
}
EOF

# -----------------------------------------------------------------------------
# 3. Vite config
# -----------------------------------------------------------------------------
cat > vite.config.ts <<'EOF'
import { defineConfig } from 'vite';
import { resolve } from 'node:path';

export default defineConfig({
  resolve: {
    alias: {
      '@game': resolve(__dirname, 'src/game'),
      '@scenes': resolve(__dirname, 'src/scenes'),
      '@ui': resolve(__dirname, 'src/ui'),
      '@bot': resolve(__dirname, 'src/bot'),
    },
  },
  build: {
    target: 'es2022',
    sourcemap: true,
  },
});
EOF

# -----------------------------------------------------------------------------
# 4. Vitest config
# -----------------------------------------------------------------------------
cat > vitest.config.ts <<'EOF'
import { defineConfig } from 'vitest/config';
import { resolve } from 'node:path';

export default defineConfig({
  resolve: {
    alias: {
      '@game': resolve(__dirname, 'src/game'),
      '@scenes': resolve(__dirname, 'src/scenes'),
      '@ui': resolve(__dirname, 'src/ui'),
      '@bot': resolve(__dirname, 'src/bot'),
    },
  },
  test: {
    environment: 'node',
    include: ['tests/unit/**/*.test.ts'],
    coverage: {
      provider: 'v8',
      include: ['src/game/**/*.ts'],
      thresholds: {
        lines: 100,
        functions: 100,
        branches: 95,
        statements: 100,
      },
    },
  },
});
EOF

# -----------------------------------------------------------------------------
# 5. Playwright config
# -----------------------------------------------------------------------------
cat > playwright.config.ts <<'EOF'
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './tests/e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  reporter: 'html',
  use: {
    baseURL: 'http://localhost:4173',
    trace: 'on-first-retry',
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'mobile', use: { ...devices['Pixel 7'] } },
  ],
  webServer: {
    command: 'npm run build && npm run preview',
    url: 'http://localhost:4173',
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
  },
});
EOF

# -----------------------------------------------------------------------------
# 6. ESLint + Prettier
# -----------------------------------------------------------------------------
cat > eslint.config.js <<'EOF'
import tseslint from '@typescript-eslint/eslint-plugin';
import tsparser from '@typescript-eslint/parser';

export default [
  {
    files: ['src/**/*.ts', 'tests/**/*.ts'],
    languageOptions: {
      parser: tsparser,
      parserOptions: { ecmaVersion: 2022, sourceType: 'module' },
    },
    plugins: { '@typescript-eslint': tseslint },
    rules: {
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }],
      '@typescript-eslint/no-explicit-any': 'error',
      'no-console': ['error', { allow: ['warn', 'error'] }],
    },
  },
  {
    files: ['src/game/**/*.ts'],
    rules: {
      'no-restricted-imports': [
        'error',
        {
          patterns: [
            { group: ['phaser', 'phaser/*'], message: 'src/game/ must not import phaser. Pure logic only.' },
          ],
        },
      ],
    },
  },
];
EOF

cat > .prettierrc <<'EOF'
{
  "semi": true,
  "singleQuote": true,
  "trailingComma": "all",
  "printWidth": 100,
  "tabWidth": 2
}
EOF

cat > .gitignore <<'EOF'
node_modules
dist
coverage
.vite
.playwright
playwright-report
test-results
*.log
.DS_Store
EOF

# -----------------------------------------------------------------------------
# 7. Conventional Commits + Agent: trailer enforcement (commit-msg hook)
# -----------------------------------------------------------------------------
mkdir -p .githooks
cat > .githooks/commit-msg <<'EOF'
#!/usr/bin/env bash
# Enforce Conventional Commits + Agent: trailer
msg_file="$1"
msg="$(cat "$msg_file")"

# Skip merge commits
if echo "$msg" | head -1 | grep -qE '^Merge '; then
  exit 0
fi

# Conventional Commits header
if ! echo "$msg" | head -1 | grep -qE '^(feat|fix|chore|refactor|test|docs|style|perf|build|ci)(\([a-z0-9-]+\))?!?: .+'; then
  echo "ERROR: First line must follow Conventional Commits: type(scope?): subject"
  echo "Got: $(echo "$msg" | head -1)"
  exit 1
fi

# Agent: trailer
if ! echo "$msg" | grep -qE '^Agent: (tech-lead|game-logic|rendering|ai-opponent|qa-test|ux-polish|code-review|human)$'; then
  echo "ERROR: Commit must include an 'Agent:' trailer naming the role."
  echo "Valid: tech-lead, game-logic, rendering, ai-opponent, qa-test, ux-polish, code-review, human"
  exit 1
fi
EOF
chmod +x .githooks/commit-msg
git config core.hooksPath .githooks 2>/dev/null || true

# -----------------------------------------------------------------------------
# 8. CI workflow (test on PR, no deploy yet)
# -----------------------------------------------------------------------------
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'EOF'
name: CI

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  gate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
      - run: npm ci
      - run: npm run lint
      - run: npm run format:check
      - run: npm run typecheck
      - run: npm run test:unit

  e2e:
    runs-on: ubuntu-latest
    needs: gate
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
      - run: npm ci
      - run: npx playwright install --with-deps chromium
      - run: npm run test:e2e
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: playwright-report
          path: playwright-report/
          retention-days: 7
EOF

# -----------------------------------------------------------------------------
# 9. Source skeleton
# -----------------------------------------------------------------------------
mkdir -p src/game src/scenes src/ui src/bot tests/unit tests/e2e public

cat > index.html <<EOF
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>$REPO_NAME</title>
  </head>
  <body>
    <div id="game"></div>
    <script type="module" src="/src/index.ts"></script>
  </body>
</html>
EOF

cat > src/index.ts <<'EOF'
// Entry point. The tech-lead agent will replace this during Phase 1.
console.warn('Bootstrap entry point. Awaiting Phase 1 scaffolding.');
EOF

cat > tests/unit/.gitkeep <<'EOF'
EOF

cat > tests/e2e/.gitkeep <<'EOF'
EOF

# -----------------------------------------------------------------------------
# 10. Install everything
# -----------------------------------------------------------------------------
echo "Installing dependencies..."
npm install
npx simple-git-hooks

echo ""
echo "✅ $REPO_NAME bootstrapped."
echo ""
echo "Next: commit the bootstrap and start Phase 1."
echo "  git add ."
echo "  git commit -m 'chore: bootstrap repo with team template"
echo ""
echo "Agent: human'"
echo "  git push origin main"
echo "  claude"
