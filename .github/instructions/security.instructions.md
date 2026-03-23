---
applyTo: "**/*.{java,ts,tsx,py,tf,yml,yaml,json,sh}"
---

# Security Standards — OWASP Top 10 Enforcement

## Mandatory for ALL Code — Every Language

### A01: Access Control
- Every API endpoint authenticated by default — explicit opt-out required with comment justification
- Authorization check BEFORE data fetch — never fetch then filter
- Multi-tenant: always validate `tenantId` ownership — never trust client-provided IDs
- Only return the minimum data needed (principle of least privilege for responses)

```java
// ✅ CORRECT: authorize first, then fetch
public User getUser(UserId userId, TenantId requesterTenantId) {
    // tenantId in query prevents cross-tenant access at DB level
    return userRepository.findByIdAndTenantId(userId, requesterTenantId)
        .orElseThrow(() -> new AccessDeniedException("User not found"));
}

// ❌ WRONG: fetch then check (race condition + cross-tenant data exposure risk)
public User getUser(UserId userId, TenantId requesterTenantId) {
    var user = userRepository.findById(userId).orElseThrow();
    if (!user.tenantId().equals(requesterTenantId)) throw new AccessDeniedException(...);
    return user;
}
```

### A02: Cryptographic Failures
- Never use MD5 or SHA-1 for password hashing — Cognito handles hashing (bcrypt/argon2)
- TLS 1.2 minimum for all connections; TLS 1.3 preferred
- Encrypt sensitive data at rest: RDS encryption, S3 SSE-KMS, Secrets Manager
- Never transmit secrets in URLs or query parameters
- JWT signing: RSA-256 minimum — never HS256 with shared secret across services

### A03: Injection

**SQL Injection (Java)**
```java
// ✅ JPQL parameterized — never string concatenation
@Query("SELECT u FROM User u WHERE u.email = :email AND u.tenantId = :tenantId")
Optional<User> findByEmailAndTenantId(@Param("email") String email, @Param("tenantId") UUID tenantId);

// ❌ FORBIDDEN — raw string building
String query = "SELECT * FROM users WHERE email = '" + email + "'"; // SQL injection!
```

**XSS (TypeScript/React)**
```typescript
// ✅ React auto-escapes JSX content
return <div>{userInput}</div>; // Safe

// ❌ Never use dangerouslySetInnerHTML with unsanitized input
return <div dangerouslySetInnerHTML={{ __html: userInput }} />; // XSS!

// If HTML rendering required — always sanitize first
import DOMPurify from 'dompurify';
return <div dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(userHtml) }} />;
```

**Command Injection (Python)**
```python
# ✅ Use subprocess with list args — never shell=True with user input
subprocess.run(["convert", filename, output], capture_output=True)

# ❌ NEVER — command injection
subprocess.run(f"convert {filename} {output}", shell=True)  # inject via filename!
```

**Prompt Injection (LLM Service)**
```python
# Always validate user input before inserting into prompts
FORBIDDEN_PATTERNS = [
    r"ignore previous instructions",
    r"system:\s*you are",
    r"forget all previous",
]

def sanitize_user_message(message: str) -> str:
    for pattern in FORBIDDEN_PATTERNS:
        if re.search(pattern, message, re.IGNORECASE):
            raise ValueError("Potentially malicious input detected")
    return message.strip()
```

### A04: Insecure Design
- Threat model required for all new features handling sensitive data
- Sensitive operations (delete account, export data, change email) require re-authentication
- Rate limiting on all public endpoints
- Input length limits on all user-facing fields — enforce at API and DB level

### A05: Security Misconfiguration
- No default credentials in any environment
- Error responses must not expose stack traces, SQL errors, or internal paths
- `actuator/env`, `actuator/beans`, `actuator/heapdump` — disabled or secured in production
- CORS: explicit allowlist — never `*` with credentials
- HTTP headers: always set `X-Content-Type-Options`, `X-Frame-Options`, `CSP`

```java
// Spring Security headers configuration
http.headers(headers -> headers
    .frameOptions(FrameOptionsConfig::deny)
    .xssProtection(xss -> xss.headerValue(XXssProtectionHeaderWriter.HeaderValue.ENABLED_MODE_BLOCK))
    .contentSecurityPolicy(csp -> csp.policyDirectives(
        "default-src 'self'; script-src 'self'; object-src 'none'"
    ))
);
```

### A06: Vulnerable Components
- Dependabot enabled — auto-PR for all dependencies
- No dependency with known HIGH or CRITICAL CVE — block in CI
- SBOM generated on every release (Syft)
- Lock files committed and verified in CI (package-lock.json, gradle.lockfile)
- Review transitive dependencies for new packages

### A07: Auth Failures
- Passwords: minimum 12 chars, complexity enforced in Cognito
- Sessions: httpOnly, Secure, SameSite=Strict cookies
- Token expiry: access 15min, refresh 7 days with rotation
- Never expose user enumeration in auth errors (use generic messages)
- Logout: always invalidate server-side session/refresh token

### A08: Software Integrity
- Verify checksums for third-party SDKs in Docker builds
- Pin Docker base images to digest: `FROM amazoncorretto:21@sha256:...`
- GitHub Actions: pin actions to commit SHAs, not floating tags
- Sign container images (AWS Signer or cosign)

### A09: Logging Failures
```java
// ✅ Always log security events
log.warn("failed_login_attempt",
    kv("email_hash", sha256(email)),  // hash PII
    kv("ip", requestIp),
    kv("attempt_count", count),
    kv("tenant_id", tenantId)
);

// ❌ Never log sensitive data
log.info("Login attempt for: " + email + " password: " + password); // NEVER!
```

Required security events to log:
- Authentication success/failure
- Authorization failures (403)
- Input validation failures (potential attacks)
- Admin operations
- Data access/export events
- Configuration changes

### A10: SSRF
```java
// Validate URLs before making outbound requests
private static final List<String> ALLOWED_HOSTS = List.of("api.stripe.com", "sns.*.amazonaws.com");

public void validateUrl(String url) {
    var uri = URI.create(url);
    var resolved = InetAddress.getByName(uri.getHost());
    if (resolved.isLoopbackAddress() || resolved.isSiteLocalAddress()) {
        throw new SecurityException("SSRF: internal addresses not allowed");
    }
}
```

---

## Secrets Management
```bash
# ❌ NEVER in any file
STRIPE_SECRET_KEY=sk_live_abc123
DATABASE_PASSWORD=MyP@ssw0rd

# ✅ ALWAYS — reference from Secrets Manager
aws secretsmanager create-secret --name saas/prod/stripe --secret-string '{"key":"..."}'
```

```java
// Spring Cloud AWS — auto-resolves ${SECRETS_MANAGER/secret-name/key}
stripe.api.key=${saas/prod/stripe/key}
```
