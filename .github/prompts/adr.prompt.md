---
name: adr
description: Create a well-structured Architecture Decision Record (ADR) for a significant technical decision
mode: edit
---

Create an Architecture Decision Record in `/docs/adr/` for the following decision.

**Decision topic:** ${input:decisionTopic}

Use the MADR (Markdown Architectural Decision Records) format. Save to `/docs/adr/NNNN-kebab-case-title.md` where NNNN is the next sequential number.

---

# ADR-NNNN: {Title — concise noun phrase describing the decision}

**Status:** Proposed | Accepted | Deprecated | Superseded by ADR-XXXX

**Date:** {today's date}

**Deciders:** {list of people involved in the decision}

**Consulted:** {list of people consulted}

---

## Context and Problem Statement

{2-3 paragraphs describing the context — what situation are we in, what problem are we trying to solve, what are the forces at play? Include any relevant constraints.}

## Decision Drivers

- {Driver 1 — e.g., performance requirement, team expertise, cost constraint}
- {Driver 2}
- {Driver 3}

## Considered Options

1. **{Option A name}** — {one-line summary}
2. **{Option B name}** — {one-line summary}
3. **{Option C name}** — {one-line summary}

## Decision Outcome

**Chosen option:** {Option X}, because {brief rationale — why this option best addresses the decision drivers}

### Consequences

**Positive:**
- {Positive consequence 1}
- {Positive consequence 2}

**Negative:**
- {Risk/downside 1 and how we'll mitigate it}
- {Risk/downside 2}

**Neutral:**
- {Things that change but are neither good nor bad}

---

## Pros and Cons of the Options

### Option A: {Name}

{Brief description}

| Pros | Cons |
|------|------|
| {pro 1} | {con 1} |
| {pro 2} | {con 2} |

### Option B: {Name}

{Brief description}

| Pros | Cons |
|------|------|
| {pro 1} | {con 1} |

### Option C: {Name}

{Brief description}

| Pros | Cons |
|------|------|
| {pro 1} | {con 1} |

---

## Implementation Notes

{Any specific implementation guidance, phased approach, or migration strategy if applicable}

## Related Decisions

- Supersedes: ADR-XXXX (if replacing a previous decision)
- Related to: ADR-XXXX
- Jira: PROJ-NNN

---

After writing the ADR, also:
1. Update the ADR index in `/docs/adr/README.md` with the new entry
2. Note any immediate actions required in the PR description
