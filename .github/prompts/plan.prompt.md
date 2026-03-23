---
name: plan
description: Decompose a feature or project idea into epics, stories, and tasks
mode: ask
---

Decompose the following feature or project idea into a structured backlog.

**Feature/Idea:** ${input:featureDescription}

---

## Planning Steps

1. **Research the codebase** — search for related existing code, patterns, and prior work
2. **Define scope** — what's in, what's out, what's deferred
3. **Decompose** into epics → user stories → technical tasks

## Expected Output

### Scope

| In Scope | Out of Scope | Future Consideration |
| -------- | ------------ | -------------------- |
|          |              |                      |

### Epics

For each epic (max 5):

#### Epic: {Title} — {Value Statement}

**Stories:**

```
As a [persona], I want to [action] so that [benefit]

Acceptance Criteria:
- Given [context], When [action], Then [result]
- Given [context], When [action], Then [result]
```

**Technical Tasks:**

- [ ] Backend: {task}
- [ ] Frontend: {task}
- [ ] Infrastructure: {task}
- [ ] Tests: {task}

**Estimation:** S / M / L / XL
**Risk:** Low / Medium / High
**Dependencies:** {list any blockers}

### Sprint Suggestion

Which stories can be parallelized, which must be sequential.
