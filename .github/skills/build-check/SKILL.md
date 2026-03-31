---
name: build-check
description: Verify that all project services (API and Web) build successfully. Check compilation errors, type errors, and lint warnings. Use before running tests, before deployment, after code changes, and on resume. Trigger when build verification, compilation check, or pre-test validation is needed.
---

# Build Check

Verify builds succeed before proceeding with tests.

## Build Commands

| Service | Build Command |
|---------|--------------|
| API (TypeScript) | `cd src/api && npm run build` |
| Web (Next.js) | `cd src/web && npm run build` |

## Steps

1. **Identify services** — Scan `src/` for service directories (api, web)
2. **Build each service** — Run the build command for each service
3. **Capture errors** — Collect compilation errors, type errors, and warnings
4. **Report** — Summarize build status per service

## Output Format

```
Service: <name>
Status: PASS | FAIL
Errors: <count>
Warnings: <count>

Details:
- <file>:<line> <error message>
```

## Notes

- Web (Next.js) requires `output: 'standalone'` in `next.config.ts`
- API uses TypeScript with Express
- No Docker or container builds — verify source builds only
