# ADR-0001: Use Hexagonal Architecture for Backend Services

**Status:** Accepted
**Date:** 2024-03-23
**Deciders:** Platform Team

---

## Context and Problem Statement

Our backend services need an architecture that allows:
- Testing business logic independently of the framework (Spring Boot) and infrastructure (PostgreSQL, AWS)
- The ability to swap infrastructure implementations (e.g., SQS → Kafka) without touching business logic
- Clear separation between what the system does (domain) and how it does it (adapters)
- Multiple entry points for the same use case (HTTP API + SQS message listener)

## Decision Drivers

- Independent testability of business logic (unit tests without Spring context)
- Framework agnosticism — business logic doesn't depend on Spring annotations
- Clear onboarding path: new engineers know exactly where to put code
- Compliance with team's TDD-first mandate (easier with decoupled design)

## Considered Options

1. **Hexagonal Architecture (Ports & Adapters)** — inward-facing domain, adapter layer outside
2. **Layered Architecture (Controller → Service → Repository)** — traditional Spring MVC layering
3. **Clean Architecture** — similar to hexagonal but with use case interactors

## Decision Outcome

**Chosen:** Hexagonal Architecture (Ports & Adapters)

Layered architecture was rejected because it creates implicit dependencies between layers,
tempting developers to bypass service layers and call repositories directly from controllers.

Clean Architecture was considered too complex for team onboarding without clear benefit over hexagonal.

### Consequences

**Positive:**
- Domain model has zero Spring/JPA annotations — fully testable without container
- Clear distinction between use cases (what) and adapters (how)
- Easier to test: mock port interfaces in unit tests, real implementations in integration tests

**Negative:**
- More files per feature compared to layered architecture
- Onboarding requires understanding of the pattern before being productive

---

## Implementation

```
src/main/java/com/saas/{service}/
├── domain/
│   ├── model/          # Pure Java — no framework annotations
│   ├── port/in/        # Use case interfaces (CreateUser, GetUser, etc.)
│   ├── port/out/       # Repository/external interfaces
│   └── service/        # Domain services
├── application/
│   └── usecase/        # Implement port/in interfaces
├── adapter/
│   ├── in/web/         # @RestController (thin — delegate to use cases)
│   ├── in/messaging/   # SQS listeners
│   └── out/persistence/ # JPA repositories
└── config/             # Spring @Configuration only
```

ArchUnit tests enforce these rules — see `ArchitectureTest.java` in each service.
