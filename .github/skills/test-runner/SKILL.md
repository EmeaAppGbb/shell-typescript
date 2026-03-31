---
name: test-runner
description: Execute the appropriate test suite (unit, Gherkin, e2e, smoke) and return structured results. Use during Phase 3 (e2e test verification), Phase 4 (red baseline verification), Phase 5 (contract type compilation), Phase 6 (API/Web/integration slices), Phase 7 (smoke tests against deployment), and on resume (re-validate test state). Trigger when running tests, checking test status, or verifying test baselines.
---

# Test Runner

Execute tests and return structured results for the orchestrator.

## Test Commands

| Type | Command |
|------|---------|
| Unit (TypeScript) | `cd src/api && npm test` |
| Gherkin | `npx cucumber-js` |
| E2E | `npx playwright test --config=e2e/playwright.config.ts` |
| Smoke | `npx playwright test --grep @smoke` |
| All | `npm run test:all` |

## Steps

1. **Verify dev servers** (for Gherkin/e2e/smoke/all) — Before running integration tests, ensure the dev servers are running:
   - Check that API is responding at `http://localhost:5001/health`
   - Check that Web is responding at `http://localhost:3000`
   - If servers are not running, start them: `cd src/api && npm run dev &` and `cd src/web && npm run dev &`
2. **Determine test type** — Select the test suite based on current phase and task
3. **Run tests** — Execute the command, capture stdout and stderr
4. **Parse results** — Extract pass/fail counts, failure details, and test names
5. **Detect flaky tests** — If a test failed, re-run it once; if it passes on retry, flag as flaky
6. **Diagnose failures** — On test failure, check server logs and console output for errors
7. **Structure output** — Format results for the orchestrator

## Output Format

```
Type: unit | gherkin | e2e | smoke | all
Pass: <count>
Fail: <count>
Flaky: <count>
Verdict: GREEN | RED | FLAKY

Failed tests:
- <test name>: <error message>
```

## Debugging Workflow

When tests fail against the dev servers:

```
1. Check server health         → Is API responding at localhost:5001/health?
2. Check server console output → Any errors in stdout/stderr?
3. Check browser console       → Any client-side errors in Playwright traces?
4. Restart servers if stuck    → Kill and restart API/Web dev servers
```

## Edge Cases

- Test runner itself fails (not assertions) → report as infrastructure failure
- Dev servers unresponsive → restart the servers
- Tests exceed 5 minutes → check for hung processes
- Always capture both stdout and stderr
