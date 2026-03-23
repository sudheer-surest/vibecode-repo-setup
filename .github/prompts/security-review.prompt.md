---
name: security-review
description: Perform a comprehensive OWASP Top 10 security review of a file, feature, or module
mode: ask
---

Perform a comprehensive security review of the following code/feature.

**Target:** ${input:fileOrFeatureDescription}

Review against the OWASP Top 10 and project security standards. For each finding, provide:
- **Severity**: CRITICAL | HIGH | MEDIUM | LOW | INFO
- **CWE ID**: e.g., CWE-89 for SQL Injection
- **Location**: file path and line range
- **Description**: what the vulnerability is and how it can be exploited
- **Fix**: concrete code fix or configuration change

---

## Review Checklist

### A01 — Broken Access Control
- [ ] All endpoints authenticated (no missing auth checks)
- [ ] Authorization checked BEFORE data access (not after)
- [ ] Multi-tenant isolation enforced (tenant_id in all queries)
- [ ] Resource ownership validated (can user A access user B's data?)
- [ ] No IDOR vulnerabilities (using opaque IDs, not sequential)
- [ ] Admin functions restricted to admin roles

### A02 — Cryptographic Failures
- [ ] No sensitive data in plaintext (database, logs, URLs)
- [ ] Strong algorithms only (no MD5, SHA-1 for security purposes)
- [ ] TLS enforced for all connections
- [ ] Secrets in AWS Secrets Manager (not env files, not code)
- [ ] JWT signed with RS256 (not HS256 with shared secret)

### A03 — Injection
- [ ] SQL: parameterized queries only (no string concatenation)
- [ ] XSS: user content escaped before HTML rendering (DOMPurify for dangerouslySetInnerHTML)
- [ ] Command injection: no `shell=True` with user input (Python)
- [ ] LDAP/NoSQL injection: parameterized queries
- [ ] Prompt injection: LLM inputs sanitized and validated
- [ ] Log injection: user data sanitized before logging

### A04 — Insecure Design
- [ ] Sensitive operations require re-authentication
- [ ] Rate limiting on sensitive endpoints
- [ ] Business logic abuse cases considered
- [ ] Threat model exists for feature

### A05 — Security Misconfiguration
- [ ] No default credentials
- [ ] Error responses don't leak internal details (stack traces, SQL errors)
- [ ] Actuator endpoints secured in production
- [ ] CORS configured with explicit allowlist (not `*`)
- [ ] Security headers set (CSP, X-Frame-Options, etc.)
- [ ] Debug mode disabled in production

### A06 — Vulnerable Components
- [ ] No known CVEs in dependencies (check OSV.dev)
- [ ] Dependencies pinned to exact versions
- [ ] No abandoned or unmaintained libraries

### A07 — Identification & Authentication Failures
- [ ] Session tokens httpOnly + Secure cookies
- [ ] Token expiry appropriate (access: 15min, refresh: 7days)
- [ ] No user enumeration in auth error messages
- [ ] Logout invalidates server-side token/session
- [ ] MFA enforced for admin operations

### A08 — Software & Data Integrity
- [ ] Deserialization from untrusted sources validated with schema
- [ ] No `eval()`, `exec()`, dynamic class loading from user input
- [ ] Dependency checksums verified

### A09 — Security Logging Failures
- [ ] Authentication events logged (success + failure)
- [ ] Authorization failures logged
- [ ] No PII/secrets in log output
- [ ] Logs include: traceId, tenantId, userId, IP

### A10 — SSRF
- [ ] Outbound URLs validated against allowlist
- [ ] No internal network access from user-supplied URLs
- [ ] DNS rebinding protection

---

## Output Format

### Summary
{X} critical, {Y} high, {Z} medium findings

### Findings

#### [SEVERITY] Finding Title (CWE-NNN)
**File:** `path/to/file.java:42-67`
**Description:** ...
**Exploit scenario:** ...
**Fix:**
```java
// vulnerable code
// fixed code
```

### Passed Checks
List items that were reviewed and found acceptable.

### Recommendations
Any proactive improvements beyond current findings.
