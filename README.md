# spec2cloud · Next.js + TypeScript Shell (Barebones)

**Transform product specifications into working applications — AI-powered, human-approved, spec-driven.**

spec2cloud is a spec-driven development framework where **specifications are the single source of truth**. Tests are generated from specs, implementation makes those tests pass — all orchestrated by an AI agent with specialized skills. Every step is resumable, auditable, and requires human approval before anything ships.

This is the **barebones Next.js + TypeScript shell** — a minimal template focused on demonstrating spec2cloud principles without infrastructure dependencies.

## Why spec2cloud?

- **Specifications are the source of truth** — not code, not comments, not wikis
- **Tests before code** — every feature has tests before implementation begins
- **Human approval at every gate** — nothing ships without your sign-off
- **Resumable from any point** — state persisted in git, pick up where you left off
- **Works for new and existing apps** — greenfield builds new, brownfield modernizes existing

## Two Paths, One Pipeline

**Greenfield** — Start with a product idea → PRD → FRD → UI prototypes → Tests → Contracts → Implementation.

**Brownfield** — Start with existing code → Extract specs → Testability gate → Green baseline or behavioral docs → Assess → Plan → Same delivery pipeline.

Both converge on the same **Phase 2 delivery**: Tests → Contracts → Implementation → Verify.

## How It Works

1. **Write a PRD** — plain-language product requirements in `specs/prd.md`
2. **Agents refine** — PRD → FRDs, reviewed through product + technical lenses
3. **Prototype** — interactive HTML wireframes you browse and approve in your browser
4. **Test-first** — Gherkin scenarios + Playwright e2e + Vitest unit tests, all failing (red baseline)
5. **Contracts** — API specs, shared TypeScript types generated from specs
6. **Implement** — agents write code to make tests green (API slice → Web slice → Integration)
7. **Ship** — deploy to Azure Container Apps; smoke tests verify production

## Quick Start

```bash
# Create your repo from this template
gh repo create my-app --template EmeaAppGbb/shell-typescript
cd my-app && npm install
cd src/web && npm install && cd ../..
cd src/api && npm install && cd ../..

# Run locally
npm run dev:all           # API + Web concurrently

# Write your PRD and let agents take over
code specs/prd.md

# Deploy to Azure
az login
./infra/deploy.sh -g my-resource-group -n my-app
```

## This Shell's Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Next.js · TypeScript · App Router · Tailwind CSS |
| Backend | Express.js · TypeScript · Node.js |
| Testing | Playwright (e2e) · Cucumber.js (BDD) · Vitest + Supertest (unit) |
| Deployment | Azure Container Apps via az CLI + az acr build |

## Key Commands

| Command | What it does |
|---------|-------------|
| `npm run dev:all` | API + Web concurrently |
| `npm run dev:api` | API server only |
| `npm run dev` | Web server only |
| `npm run test:all` | Unit + BDD + e2e tests |
| `npm run test:api` | Unit tests (API) |
| `npm run build:all` | Production build (API + Web) |
| `./infra/deploy.sh -g <rg> -n <app>` | Provision + build + deploy to Azure |
| `./infra/teardown.sh -g <rg>` | Delete all Azure resources |

## Prerequisites

- **Node.js 20+** — runtime
- **npm** — package manager
- **Azure CLI** — for deployment (optional for local dev)

## Learn More

- [Core Concepts](docs/concepts.md)
- [Greenfield Guide](docs/greenfield.md)
- [Brownfield Guide](docs/brownfield.md)

## Extending

- **Skills** (`.github/skills/`) — specialized agent procedures following the [agentskills.io](https://agentskills.io) standard
- **Orchestrator** (`AGENTS.md`) — the central loop; modify phases, gates, or add new ones
- **Community skills** — discover and publish skills at [skills.sh](https://skills.sh/)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines. Please read our [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

To report vulnerabilities, see [SECURITY.md](SECURITY.md).

## License

[ISC](LICENSE)

---

**From idea to working app — spec-driven, AI-powered, human-approved.**
