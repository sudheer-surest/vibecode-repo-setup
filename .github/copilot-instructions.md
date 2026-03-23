# Copilot Scaffold — Repository Instructions

> Injected into every Copilot chat in this repository.
> Defines universal coding standards, quality gates, and development principles.
> Clone this repo, customize to your stack, delete what you don't need.

---

## What This Repo Is

A **stack-agnostic scaffold** for GitHub Copilot-assisted development.
Language-specific standards auto-activate via `applyTo` glob patterns in `.github/instructions/`.
Specialized agents and reusable prompts work with any tech stack.

## Repository Structure

```
.github/
  copilot-instructions.md          → This file (repo-wide Copilot context)
  instructions/                     → Language & domain coding standards (auto-applied)
    python.instructions.md          → Python (applyTo: **/*.py)
    typescript.instructions.md      → TypeScript/JavaScript (applyTo: **/*.{ts,tsx,js,jsx})
    java.instructions.md            → Java/Kotlin (applyTo: **/*.{java,kt})
    go.instructions.md              → Go (applyTo: **/*.go)
    rust.instructions.md            → Rust (applyTo: **/*.rs)
    swift.instructions.md           → Swift (applyTo: **/*.swift)
    testing.instructions.md         → Universal testing standards
    security.instructions.md        → OWASP security enforcement
    commit-pr.instructions.md       → Git workflow & PR standards
    documentation.instructions.md   → Documentation standards
  agents/                           → Specialized AI agents
    planner.agent.md                → Feature decomposition & backlog creation
    architect.agent.md              → System design, diagrams, ADRs
    tdd.agent.md                    → Test-Driven Development
    researcher.agent.md             → Codebase exploration & research
    reviewer.agent.md               → Code review with severity ratings
    security.agent.md               → OWASP vulnerability scanning & fixing
    refactor.agent.md               → Dead code removal, complexity reduction
    docs.agent.md                   → Documentation generation
  prompts/                          → Reusable prompt templates
    plan.prompt.md                  → Feature planning & decomposition
    implement.prompt.md             → Implementation workflow
    test.prompt.md                  → Test generation
    review.prompt.md                → Code review
    debug.prompt.md                 → Systematic debugging
    refactor.prompt.md              → Refactoring workflow
    research.prompt.md              → Technical research
    optimize.prompt.md              → Performance optimization
    document.prompt.md              → Documentation generation
    threat-model.prompt.md          → STRIDE threat modeling
    adr.prompt.md                   → Architecture Decision Records
docs/
  adr/                              → Architecture Decision Records
  diagrams/                         → System diagrams (Mermaid)
```

---

## Universal Standards (All Languages)

### Security (OWASP Top 10 — always enforced)
- Zero hardcoded secrets — use environment variables or a secret manager
- All user input validated and sanitized at system boundaries
- SQL/NoSQL queries use parameterized queries only — no string concatenation
- API endpoints require authentication unless explicitly opted out with justification
- Sensitive data (PII, tokens, passwords) never appears in logs
- Dependencies scanned for known CVEs; pin versions in production

### Code Quality
- Max function length: 50 lines — extract helpers for longer logic
- Cyclomatic complexity max: 10 per function
- All code must pass linting before commit
- Prefer immutability — create new objects, don't mutate existing ones
- Many small files > few large files (200–400 lines typical, 800 max)
- Handle errors explicitly — never silently swallow exceptions
- Validate all inputs at system boundaries — never trust external data
- Fail fast with clear, actionable error messages

### Testing
- Write the failing test FIRST, then implement minimum code to pass (TDD)
- Unit test coverage gates: ≥80% line coverage, ≥70% branch coverage
- Every API endpoint needs an integration test
- Co-locate tests with source files
- Test names describe behavior: `should_returnError_when_inputInvalid`

### Architecture
- Clean architecture / hexagonal patterns for backend services
- Feature-based folder structure for frontend apps
- Separate domain logic from infrastructure concerns
- Design for testability — inject dependencies, don't hardcode them
- API-first: define contract (OpenAPI, GraphQL schema) before implementation

### Observability
- Structured JSON logs only (no unstructured print statements)
- Include correlation IDs in log entries where available
- Standard log levels: `debug`, `info`, `warn`, `error`

### Git & PRs
- Branches: `feature/<ticket>-short-desc`, `fix/<ticket>-desc`
- Conventional Commits: `feat`, `fix`, `docs`, `test`, `chore`, `refactor`, `perf`, `ci`, `build`
- Never commit directly to `main` or `release/*`
- PRs require: passing CI, ≥1 approval, CHANGELOG updated if user-facing

---

## Available Agents

| Agent | Purpose |
|-------|---------|
| `@planner` | Feature decomposition into epics, stories, tasks |
| `@architect` | System design, C4 diagrams, ADRs, architecture reviews |
| `@tdd` | Test-Driven Development (Red → Green → Refactor) |
| `@researcher` | Research-first codebase exploration before changes |
| `@reviewer` | Code review with confidence scores and severity ratings |
| `@security` | OWASP Top 10 vulnerability scanning and fixing |
| `@refactor` | Dead code removal, duplication cleanup, complexity reduction |
| `@docs` | Documentation generation and sync |

## Available Prompts

| Prompt | Use Case |
|--------|----------|
| `plan` | Decompose features into epics, stories, tasks |
| `implement` | Guided implementation workflow |
| `test` | Generate tests (unit, integration, e2e) |
| `review` | Structured code review with severity output |
| `debug` | Systematic debugging and root-cause analysis |
| `refactor` | Code improvement and cleanup |
| `research` | Technical research and exploration |
| `optimize` | Performance analysis and optimization |
| `document` | Documentation generation |
| `threat-model` | STRIDE threat modeling |
| `adr` | Architecture Decision Records |

---

## Important File Locations

- **Instructions**: `.github/instructions/` — coding standards per language (auto-applied)
- **Agents**: `.github/agents/` — specialized AI development agents
- **Prompts**: `.github/prompts/` — reusable workflow templates
- **ADRs**: `docs/adr/` — architecture decision records
- **Diagrams**: `docs/diagrams/` — C4 and sequence diagrams in Mermaid