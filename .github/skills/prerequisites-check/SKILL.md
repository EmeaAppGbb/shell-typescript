---
name: prerequisites-check
description: Validate that all required tools and dependencies are installed before starting the spec2cloud flow. Checks Node.js, npm, git, and Playwright browsers. Run at session start, before Phase 0, or when a user reports environment issues.
---

# Prerequisites Check

Validate that the development environment has everything needed to run the spec2cloud pipeline.

## When to Run

- At the start of every new spec2cloud session (before Phase 0)
- When a user reports build, test, or environment failures
- After cloning the repository for the first time
- When the `resume` skill detects a fresh environment

## Required Tools

| Tool | Minimum Version | Check Command | Purpose |
|------|----------------|---------------|---------|
| Node.js | 20.x | `node --version` | Runtime for API and Web |
| npm | 10.x | `npm --version` | Package management |
| git | 2.x | `git --version` | Version control |

## Optional Tools

| Tool | Check Command | Purpose | Impact if Missing |
|------|--------------|---------|-------------------|
| Playwright browsers | `npx playwright --version` | E2E and Cucumber @ui tests | E2E tests will fail; unit tests still work |
| GitHub CLI | `gh --version` | PR creation, repo management | Manual git workflows still work |
| Azure CLI (`az`) | `az --version` | Azure deployment | Deploy commands won't work; local dev unaffected |

## Procedure

### Step 1: Check Required Tools

Run each check command. For each tool:
- If present: log version and ✅
- If missing: log ❌ and add to `missing` list with install instructions

```bash
# Node.js
node --version   # expect v20.x or higher

# npm
npm --version    # expect 10.x or higher

# git
git --version    # expect 2.x or higher
```

**If any required tool is missing → STOP. Report the missing tools with install instructions and do not proceed.**

### Step 2: Check Project Dependencies

Verify that `node_modules` exists for root, API, and Web:

```bash
# Root dependencies (Cucumber, Playwright, etc.)
[ -d "node_modules" ] && echo "✅ Root deps installed" || echo "❌ Run: npm install"

# API dependencies
[ -d "src/api/node_modules" ] && echo "✅ API deps installed" || echo "❌ Run: cd src/api && npm install"

# Web dependencies
[ -d "src/web/node_modules" ] && echo "✅ Web deps installed" || echo "❌ Run: cd src/web && npm install"
```

**If any are missing → offer to install them automatically.** Run:

```bash
npm install
cd src/api && npm install && cd ../..
cd src/web && npm install && cd ../..
```

### Step 3: Check Playwright Browsers

```bash
npx playwright install --dry-run 2>&1 || echo "Browsers not installed"
```

If browsers are missing, offer to install:

```bash
npx playwright install
```

> **Note:** On Linux, system dependencies may also be needed: `npx playwright install-deps`

### Step 4: Verify API Build

```bash
cd src/api && npm run build
```

If the build fails, report the error. Common causes:
- Missing dependencies (go back to Step 2)
- TypeScript version mismatch (check `src/api/package.json`)

### Step 5: Quick Smoke Test

Start the API server and verify it responds:

```bash
cd src/api && npm run dev &
API_PID=$!
sleep 3
curl -sf http://localhost:5001/health && echo "✅ API responds" || echo "❌ API failed to start"
kill $API_PID 2>/dev/null
```

## Output Format

Present results as a summary table:

```
╔══════════════════════════════════════════════╗
║         spec2cloud Prerequisites Check       ║
╠══════════════════════════════════════════════╣
║ Node.js 20.x          ✅  v20.18.0          ║
║ npm 10.x              ✅  10.8.2            ║
║ git 2.x               ✅  2.43.0            ║
║ Root dependencies     ✅  installed          ║
║ API dependencies      ✅  installed          ║
║ Web dependencies      ✅  installed          ║
║ Playwright browsers   ✅  installed          ║
║ API build             ✅  compiles           ║
║ API health            ✅  responds           ║
╠══════════════════════════════════════════════╣
║ Result: READY                                ║
╚══════════════════════════════════════════════╝
```

If anything fails:

```
╠══════════════════════════════════════════════╣
║ Result: NOT READY — 2 issues to fix          ║
║                                              ║
║ 1. Run: npm install                          ║
║ 2. Run: npx playwright install               ║
╚══════════════════════════════════════════════╝
```

## Install Instructions (for missing tools)

### Node.js
```bash
# macOS (Homebrew)
brew install node@20

# Linux (NodeSource)
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Windows (winget)
winget install OpenJS.NodeJS.LTS

# Any platform (nvm — recommended)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash
nvm install 20
nvm use 20
```

### Git
```bash
# macOS
brew install git

# Linux
sudo apt-get install git

# Windows
winget install Git.Git
```

### GitHub CLI (optional)
```bash
# macOS
brew install gh

# Linux
sudo apt-get install gh

# Windows
winget install GitHub.cli
```

## Integration with Phase 0

Phase 0 (Shell Setup) should invoke this skill as its first action. If prerequisites are not met, Phase 0 cannot proceed. The orchestrator should:

1. Invoke `prerequisites-check`
2. If result is NOT READY → present fixes to user, offer auto-install
3. If result is READY → proceed with Phase 0 scaffolding
