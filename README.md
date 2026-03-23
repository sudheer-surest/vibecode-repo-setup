# SaaS Platform

Production-grade, multi-tenant SaaS platform with web, mobile, and AI/LLM capabilities.

## Quick Start

```bash
# Clone and setup
git clone <repo-url>
cd vibecode-repo-setup
chmod +x scripts/setup.sh
./scripts/setup.sh
```

## Monorepo Structure

```
apps/
  web/                → Next.js 14 (App Router) — primary web app
  mobile/             → React Native 0.74 + Expo SDK 51
  admin/              → Internal admin dashboard
services/
  api-gateway/        → Spring Cloud Gateway — single entry point
  auth-service/       → Identity, JWT, AWS Cognito integration
  user-service/       → User & tenant management
  llm-service/        → AI features (FastAPI + LangChain)
  billing-service/    → Subscriptions (Stripe)
  notification-service/ → Email/push/in-app (SES + SNS)
packages/
  shared-types/       → TypeScript types (isomorphic)
  ui-components/      → Shared React component library
  shared-utils/       → Shared utilities
infra/                → Terraform 1.8+ (AWS)
docs/                 → ADRs, diagrams, API specs, runbooks
```

## Tech Stack

| Area | Technology |
|------|-----------|
| Backend | Java 21, Spring Boot 3.3 |
| Frontend | Next.js 14, TypeScript, TailwindCSS, shadcn/ui |
| Mobile | React Native 0.74, Expo SDK 51, Detox |
| AI/LLM | Python 3.12, FastAPI, LangChain/LangGraph |
| Database | PostgreSQL 16 (RDS Aurora Serverless v2) |
| Cache | Redis 7 (ElastiCache) |
| Auth | AWS Cognito + Spring Security |
| Messaging | AWS SQS + SNS |
| IaC | Terraform 1.8+, AWS |
| CI/CD | GitHub Actions |

## Development

```bash
# Start local infrastructure (Docker)
docker compose -f docker/docker-compose.local.yml up -d

# Run a Java service
cd services/user-service
./gradlew bootRun

# Run the web app
cd apps/web
npm run dev

# Run the mobile app
cd apps/mobile
npx expo start

# Run all Java tests
./gradlew test

# Run integration tests
./gradlew integrationTest
```

## GitHub Copilot Integration

This repo is fully configured for AI-assisted development. Key files:

| File | Purpose |
|------|---------|
| `.github/copilot-instructions.md` | Repo-level context for all Copilot chats |
| `.github/instructions/*.instructions.md` | Language/layer-specific coding standards |
| `.github/agents/*.agent.md` | Specialized agents (planner, architect, tdd, security, infra, llm-dev) |
| `.github/prompts/*.prompt.md` | Reusable prompt templates |
| `.vscode/mcp.json` | MCP server configuration (GitHub, Jira, Playwright, etc.) |

### Key Agents
- `@planner` — Feature decomposition, backlog generation
- `@architect` — System design, ADRs, Mermaid diagrams
- `@tdd` — Test-driven development enforcement
- `@security` — OWASP security review and fixes
- `@infra` — Terraform generation and IaC review
- `@llm-dev` — LangChain agent and prompt engineering

### Key Prompts (in `.github/prompts/`)
- `feature-breakdown` — PRD → epics → stories
- `tdd-feature` — TDD implementation workflow
- `security-review` — OWASP Top 10 audit
- `api-contract` — OpenAPI spec generation
- `infra-gen` — Terraform module generation
- `threat-model` — STRIDE threat modeling

## Contributing

1. Create a branch: `feature/PROJ-NNN-description`
2. Write failing tests first (TDD)
3. Implement minimum code to pass tests
4. Ensure all CI checks pass
5. PR title must start with Jira ticket: `PROJ-123: Description`
6. Get at least 1 approval

See `.github/instructions/commit-pr.instructions.md` for full guidelines.

## Security

- Report security vulnerabilities via private disclosure to `security@example.com`
- See `.github/instructions/security.instructions.md` for security standards
- Scheduled security scans run every Monday (`security-scan.yml`)

## Documentation

- **ADRs**: `/docs/adr/` — architectural decisions
- **API Specs**: `/docs/api/` — OpenAPI 3.1 specs
- **Diagrams**: `/docs/diagrams/` — C4 and sequence diagrams
- **Runbooks**: `/docs/runbooks/` — operational procedures
