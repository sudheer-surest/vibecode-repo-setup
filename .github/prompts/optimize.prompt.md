---
name: optimize
description: Performance analysis and optimization
mode: ask
---

Analyze and optimize the performance of the following code or system.

**Target:** ${input:targetDescription}

---

## Optimization Workflow

### 1. Identify the Bottleneck

- What is slow or resource-intensive?
- How is performance measured? (latency, throughput, memory, CPU)
- What's the baseline measurement?
- What's the target performance?

### 2. Profile

- Identify the hot path (where most time/resources are spent)
- Look for: N+1 queries, unnecessary allocations, blocking I/O, inefficient algorithms
- Check database query plans if applicable
- Review caching strategy

### 3. Analyze

Common performance issues:

- **N+1 queries** → Batch/join queries, eager loading
- **Unbounded collections** → Pagination, streaming
- **Blocking I/O** → Async, connection pooling
- **Repeated computation** → Caching, memoization
- **Inefficient algorithms** → Better data structures, algorithmic improvement
- **Memory leaks** → Resource cleanup, weak references
- **Large payloads** → Compression, selective fields, pagination

### 4. Optimize

- Apply ONE optimization at a time
- Measure the impact of each change
- Ensure correctness (run tests after each change)
- Document the tradeoff (space vs time, complexity vs performance)

### 5. Verify

- Compare before/after measurements
- Ensure no regression in correctness
- Load test if applicable

## Output Format

```markdown
## Performance Optimization: {Target}

### Baseline

- {Metric}: {measurement}

### Bottleneck Analysis

| Hotspot    | Impact       | Root Cause      |
| ---------- | ------------ | --------------- |
| {location} | {% of total} | {why it's slow} |

### Optimizations Applied

| #   | Change        | Before   | After    | Improvement |
| --- | ------------- | -------- | -------- | ----------- |
| 1   | {description} | {metric} | {metric} | {%}         |

### Tradeoffs

- {What was gained vs what was traded}

### Remaining Opportunities

- {Future optimizations not yet applied}
```

## Rules

- Measure before optimizing — never guess
- Optimize the bottleneck, not the convenient code
- One change at a time, measured independently
- Don't sacrifice readability for micro-optimizations
- Ensure tests pass after every change
