---
name: research
description: Technical research and codebase exploration
mode: ask
---

Research the following topic or area of the codebase.

**Research Question:** ${input:researchQuestion}

---

## Research Steps

### 1. Define Scope

- What exactly are we trying to understand?
- What decisions depend on this research?
- What's the boundary of investigation?

### 2. Explore

- Search the codebase for relevant code, patterns, and prior work
- Read documentation, ADRs, and comments
- Map dependencies and relationships
- Check external resources if needed (libraries, APIs, specifications)

### 3. Analyze

- What patterns are in use?
- What are the tradeoffs of the current approach?
- What alternatives exist?
- What are the risks and constraints?

### 4. Report

## Output Format

```markdown
## Research: {Topic}

### Context

{Why this research was needed}

### Findings

{Detailed findings with evidence — cite specific files and line numbers}

### Comparison (if evaluating alternatives)

| Criteria    | Option A     | Option B     | Option C     |
| ----------- | ------------ | ------------ | ------------ |
| {criterion} | {assessment} | {assessment} | {assessment} |

### Recommendations

1. {Recommendation with supporting evidence}
2. {Recommendation with supporting evidence}

### Open Questions

- {Questions that need further investigation or human input}
```
