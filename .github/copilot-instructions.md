# SaaS Platform — GitHub Copilot Repository Instructions

> This file is automatically injected into every Copilot chat in this repository.
> It defines the project context, tech stack, and non-negotiable standards.

---

## Project Overview

Production-grade, multi-tenant SaaS platform with web, mobile, and AI/LLM capabilities.
Built as a monorepo with Turborepo. All services are independently deployable.

---

## Monorepo Structure

```
apps/
  web/                → Next.js 14 (App Router), TypeScript, TailwindCSS, shadcn/ui
  mobile/             → React Native 0.74, Expo SDK 51, TypeScript
  admin/              → Next.js 14, TypeScript (internal admin dashboard)
services/
  api-gateway/        → Java 21, Spring Boot 3.3, Spring Cloud Gateway
  auth-service/       → Java 21, Spring Boot 3.3, Spring Security, AWS Cognito
  user-service/       → Java 21, Spring Boot 3.3, PostgreSQL, Flyway
  llm-service/        → Python 3.12, FastAPI, LangChain/LangGraph
  billing-service/    → Java 21, Spring Boot 3.3, Stripe SDK
  notification-service/ → Java 21, Spring Boot 3.3, AWS SES/SQS/SNS
packages/
  shared-types/       → TypeScript shared types and interfaces
  ui-components/      → Shared React component library (Storybook)
  shared-utils/       → Shared utility functions (isomorphic)
infra/                → Terraform 1.8+, AWS (ECS Fargate, RDS Aurora, ElastiCache)
docs/                 → ADRs, Mermaid diagrams, OpenAPI specs, runbooks
```

---

## Tech Stack Reference

| Layer | Technology |
|---|---|
| Language | Java 21, Python 3.12, TypeScript 5, Node.js 20 LTS |
| Backend | Spring Boot 3.3, FastAPI 0.110+ |
| Frontend | Next.js 14 (App Router), React 18, TailwindCSS 3, shadcn/ui |
| Mobile | React Native 0.74, Expo SDK 51 |
| Database | PostgreSQL 16 (RDS Aurora Serverless v2), Redis 7 (ElastiCache) |
| Auth | AWS Cognito + Spring Security OAuth2 Resource Server |
| Messaging | AWS SQS (point-to-point), AWS SNS (fan-out/notifications) |
| LLM | LangChain 0.2+, LangGraph, OpenAI GPT-4o / Anthropic Claude |
| IaC | Terraform 1.8+, AWS provider 5.x |
| Containers | Docker, AWS ECS Fargate, Amazon ECR |
| CI/CD | GitHub Actions |
| Observability | OpenTelemetry, AWS CloudWatch, Datadog |

---

## Non-Negotiable Standards

### Security (OWASP Top 10 — always enforce)
- Zero hardcoded secrets — always use AWS Secrets Manager or environment variables
- All user input must be validated and sanitized at service boundaries
- SQL queries via JPA/JPQL only — no raw string concatenation
- All API endpoints require authentication unless explicitly marked `@PermitAll`
- Sensitive data (PII, tokens) must be masked in logs
- No `console.log` of request bodies or auth tokens in any environment

### Code Quality
- TypeScript: strict mode enabled, zero `any` without `// reason: ...` comment
- Java: no field injection (`@Autowired`); always constructor injection
- Python: type hints required on all public functions; Pydantic models for all I/O
- All code must pass linting before PR: ESLint/Prettier (TS), Checkstyle/Spotless (Java), Ruff (Python)
- Max function length: 50 lines (Java/Python), 40 lines (TypeScript components)
- Cyclomatic complexity max: 10

### Testing (TDD — tests before implementation)
- Write the failing test FIRST, then implement the minimum code to pass
- Unit test coverage gates: 80% line coverage, 70% branch coverage
- Every API endpoint needs integration test with Testcontainers
- Every async flow needs a contract test (Pact)
- Mobile: Detox E2E for all critical user flows

### Architecture
- Hexagonal architecture for all backend Java services (ports & adapters)
- Feature-based folder structure for frontend apps
- Co-locate tests with source files (e.g., `UserService.ts` and `UserService.test.ts`)
- Multi-tenancy: tenant isolation at DB (row-level security), API (JWT claims), and storage (S3 prefix)

### Multi-tenancy
- Every DB query must include `tenant_id` WHERE clause
- Tenant context extracted from JWT `tenantId` claim, stored in `TenantContext` thread-local (Java)
- Never expose cross-tenant data — always validate ownership before returning data

### Observability
- Structured JSON logs only (no unstructured strings)
- Every log entry must include: `traceId`, `spanId`, `tenantId`, `userId` where available
- Use `log.info/warn/error` with structured fields — never string interpolation in log statements
- OpenTelemetry instrumentation on all service entry/exit points

### API Design
- OpenAPI 3.1 spec defined FIRST, then implementation
- RESTful conventions: nouns in paths, HTTP verbs for actions, 200/201/204/400/401/403/404/422/500
- Pagination: cursor-based for large collections, max page size 100
- Versioning: URL path (`/api/v1/...`), never break v1 without migration guide

### Git & PRs
- Branches: `feature/PROJ-NNN-short-description`, `fix/PROJ-NNN-description`, `release/vX.Y.Z`
- PR title must start with Jira ticket: `PROJ-123: Add user authentication`
- Conventional Commits: `feat`, `fix`, `docs`, `test`, `chore`, `refactor`, `perf`, `ci`, `build`
- Never commit directly to `main` or `release/*`
- PR must have: passing CI, at least 1 approval, linked Jira ticket, updated CHANGELOG

---

## Architecture Patterns

- **Backend**: Hexagonal (ports & adapters), CQRS for read-heavy domains, Saga for distributed transactions
- **Frontend**: Feature-sliced design, React Query for server state, Zustand for client state
- **Mobile**: Feature modules, React Query + MMKV for offline-first
- **Events**: Domain events via SQS → SNS fan-out, event sourcing for audit-critical flows
- **Security**: Zero-trust between services (mTLS via AWS App Mesh), JWT for external, IAM roles for internal

---

## Important File Locations

- ADRs: `/docs/adr/` — record every significant technical decision
- API Specs: `/docs/api/` — OpenAPI YAML files per service
- Diagrams: `/docs/diagrams/` — C4 and sequence diagrams in Mermaid
- Runbooks: `/docs/runbooks/` — operational procedures
- IaC Modules: `/infra/modules/` — reusable Terraform modules
- OPA Policies: `/infra/policies/` — infrastructure compliance policies
