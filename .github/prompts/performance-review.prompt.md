---
name: performance-review
description: Analyze code or database queries for performance issues and suggest optimizations with benchmarks
mode: ask
---

Perform a performance review of the following code and identify bottlenecks, anti-patterns, and optimization opportunities.

**Target:** ${input:fileOrCodeDescription}

## Review Areas:

### Database Query Analysis
- N+1 query detection (look for queries inside loops)
- Missing indexes (examine WHERE, JOIN, ORDER BY clauses)
- Missing `tenant_id` index (every multi-tenant query needs this)
- Full table scans vs index seeks
- Over-fetching: `SELECT *` vs `SELECT specific_columns`
- Missing pagination on large result sets
- Inefficient JOINs vs alternatives

**For each query issue found:**
```sql
-- BEFORE (problem)
-- Explain: why this is slow (rows examined, lock risk, etc.)

-- AFTER (optimized)
-- Expected improvement: X% faster, index used: idx_name
```

### Java/Spring Performance
- Lazy vs Eager loading (JPA N+1 with `@OneToMany`)
- Missing `@Transactional(readOnly = true)` on read operations
- Unnecessary object creation in hot paths
- Blocking I/O in reactive/virtual thread context
- Missing caching for expensive, cacheable computations
- Synchronization bottlenecks

```java
// BEFORE — N+1 problem
List<User> users = userRepository.findByTenantId(tenantId);
users.forEach(u -> u.getRoles().size()); // N additional queries!

// AFTER — eager join fetch
@Query("SELECT u FROM User u LEFT JOIN FETCH u.roles WHERE u.tenantId = :tenantId")
List<User> findByTenantIdWithRoles(@Param("tenantId") UUID tenantId);
```

### TypeScript/React Performance
- Unnecessary re-renders (missing memo, incorrect deps array)
- Large bundle size (missing code splitting)
- Waterfalls: sequential requests that could be parallel
- Missing React Query caching or wrong staleTime
- Heavy computations on render thread (should be Web Worker)

### API Performance
- Missing response caching headers
- Over-fetching: returning 50 fields when client needs 5
- Missing compression (gzip/brotli)
- Synchronous operations that could be async/queued
- Missing connection pooling

### Infrastructure Performance
- Instance/container sizing
- Missing CDN for static assets
- Synchronous calls to downstream services (could be async)
- Missing ElastiCache for repeated expensive queries

## Output Format

### Summary
| Category | Issues Found | Critical | High | Medium |
|----------|-------------|---------|------|--------|

### Critical Findings (fix immediately)
For each:
- **Issue:** description
- **Impact:** X% slower, Y ms added latency, Z extra DB queries
- **Root Cause:** technical explanation
- **Fix:** code change
- **Expected Improvement:** measurable outcome

### High Priority Findings
...

### Recommendations
- Quick wins (< 1 day effort)
- Medium-term improvements (sprint-level work)
- Long-term architectural changes

### Benchmark Targets
Suggest specific performance targets after optimizations:
- p50 latency: < X ms
- p99 latency: < X ms
- Throughput: X req/s at Y% CPU
