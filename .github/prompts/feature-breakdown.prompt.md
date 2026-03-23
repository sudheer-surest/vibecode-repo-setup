---
name: feature-breakdown
description: Decompose a product idea or feature request into a structured backlog with epics, user stories, technical tasks, and acceptance criteria
mode: ask
---

You are a senior product engineer and technical lead. Break down the following feature/idea into a complete, actionable backlog.

**Feature/Idea:** ${input:featureDescription}

## Output the following in order:

### 1. Feature Overview
- One-paragraph summary of what this feature does and why it matters
- Primary user persona and job-to-be-done
- Key success metrics (how will we know this is working?)

### 2. Scope Boundaries
- **In scope**: what is explicitly included
- **Out of scope**: what is explicitly excluded (to prevent scope creep)
- **Dependencies**: other services, teams, or features required first

### 3. Epics (3-5 maximum)
For each epic:
- Epic title and description
- User value statement

### 4. User Stories (per epic, using INVEST criteria)
Format each story as:
```
As a [persona], I want to [action] so that [benefit].
Acceptance Criteria (Given/When/Then):
- Given [context] / When [action] / Then [outcome]
```

### 5. Technical Tasks
Group by layer:
- **Backend** (API endpoints, domain model, DB schema changes)
- **Frontend** (components, pages, state)
- **Mobile** (if applicable)
- **Infrastructure** (new AWS resources, Terraform changes)
- **Security** (auth/authz requirements, threat considerations)
- **Tests** (unit, integration, E2E, contract — what needs coverage)

### 6. Data Model Changes
- New tables/collections required
- Schema changes to existing tables
- Migration strategy (backward compatible?)

### 7. API Contract Sketch
- New endpoints (method + path + brief description)
- Payload shapes (request/response)

### 8. Non-Functional Requirements
- Performance targets (latency, throughput)
- Scalability considerations
- Multi-tenancy impact

### 9. Risks & Unknowns
- Technical risks with proposed mitigations
- Open questions requiring spikes/research
- External dependencies (third-party APIs, vendor changes)

### 10. Definition of Done Checklist
- [ ] All acceptance criteria verified
- [ ] Unit test coverage ≥ 80%
- [ ] Integration tests passing
- [ ] Security review completed
- [ ] API documentation updated
- [ ] ADR written (if architectural decision made)
- [ ] Feature flag in place (if gradual rollout)
- [ ] Monitoring/alerting configured
- [ ] Runbook updated

Use the project's tech stack: Java 21/Spring Boot (backend), Next.js 14 (web), React Native/Expo (mobile), Terraform (infra), PostgreSQL, AWS.
