---
name: adr
description: Create an Architecture Decision Record
mode: ask
---

Create an Architecture Decision Record for the following decision.

**Decision Topic:** ${input:decisionTopic}

Search the codebase for relevant context and existing ADRs before writing.

---

## ADR Template (MADR Format)

```markdown
# {NNNN} — {Decision Title}

## Status
Proposed

## Context
{What is the issue we're seeing that motivates this decision?
Include technical constraints, business requirements, and relevant context.}

## Decision Drivers
- {Driver 1 — what factor influenced this decision?}
- {Driver 2}
- {Driver 3}

## Considered Options
1. **{Option A}** — {brief description}
2. **{Option B}** — {brief description}
3. **{Option C}** — {brief description}

## Comparison

| Criteria | Option A | Option B | Option C |
|----------|----------|----------|----------|
| {criterion 1} | {assessment} | {assessment} | {assessment} |
| {criterion 2} | {assessment} | {assessment} | {assessment} |
| {criterion 3} | {assessment} | {assessment} | {assessment} |

## Decision
Chosen option: **"{Option X}"**, because {justification linking back to decision drivers}.

## Consequences

### Positive
- {Positive consequence}
- {Positive consequence}

### Negative
- {Negative consequence and how it will be mitigated}
- {Negative consequence and how it will be mitigated}

### Neutral
- {Neutral consequence — things that change but aren't clearly positive or negative}
```

Save to: `docs/adr/{NNNN}-{kebab-case-title}.md`

Number sequentially from existing ADRs.
