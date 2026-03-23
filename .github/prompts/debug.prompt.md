---
name: debug
description: Systematic debugging and root-cause analysis
mode: ask
---

Debug the following issue systematically.

**Problem:** ${input:problemDescription}

---

## Debugging Workflow

### 1. Reproduce

- Understand the exact steps to reproduce
- Identify the expected vs actual behavior
- Note the environment and conditions

### 2. Gather Evidence

- Search the codebase for the relevant code paths
- Read error messages, stack traces, and logs
- Identify which component is producing the error
- Check recent changes that might have caused the regression

### 3. Form Hypotheses

List possible root causes, ordered by likelihood:

1. {Most likely cause — evidence: ...}
2. {Second most likely — evidence: ...}
3. {Third most likely — evidence: ...}

### 4. Test Hypotheses

For each hypothesis:

- What would we expect to see if this is the cause?
- What test or check can confirm or eliminate it?
- Execute the check and record the result

### 5. Root Cause

- Identify the confirmed root cause
- Explain the chain of events that leads to the bug
- Identify if there are related issues that share the same root cause

### 6. Fix

- Implement the minimal fix
- Write a test that would have caught this bug
- Verify the fix resolves the original issue
- Check for related occurrences of the same pattern

### 7. Prevention

- What testing gap allowed this bug?
- Should a linting rule catch this pattern?
- Should documentation be updated?

## Output

```markdown
## Debug Report: {Issue Title}

### Symptoms

{What was observed}

### Root Cause

{What actually went wrong and why}

### Fix

{Code changes made}

### Test Added

{Test that prevents regression}

### Prevention

{Recommendations to prevent similar issues}
```
