---
name: review
description: Perform a structured code review with severity ratings
mode: ask
---

Perform a code review on the following code or changes.

**Target:** ${input:targetDescription}

---

## Review Checklist

### Correctness

- [ ] Logic handles all expected cases
- [ ] Edge cases covered
- [ ] Error handling is explicit and appropriate
- [ ] No race conditions or null pointer risks

### Security

- [ ] No hardcoded secrets
- [ ] Input validated and sanitized
- [ ] Queries parameterized
- [ ] Auth/authz checks present

### Performance

- [ ] No N+1 queries
- [ ] No unbounded collections
- [ ] No blocking I/O on hot paths

### Maintainability

- [ ] Functions are small and single-purpose
- [ ] Naming is clear
- [ ] Tests are present and meaningful
- [ ] Consistent with codebase patterns

## Output Format

### Summary

{Overall assessment in 2-3 sentences}

### Confidence: {1-5}/5

### Findings

For each finding:

```
**{BLOCKER|CRITICAL|MAJOR|MINOR|NITPICK}: {Title}**
File: {path}:{line}
Issue: {what's wrong}
Impact: {what could go wrong}
Fix: {suggested code change}
```

### What's Good

- {Positive observations}

### Verdict

APPROVE / APPROVE WITH COMMENTS / REQUEST CHANGES / NEEDS DISCUSSION
