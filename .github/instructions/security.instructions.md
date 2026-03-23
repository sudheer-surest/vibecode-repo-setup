---
applyTo: "**/*.{java,kt,ts,tsx,js,jsx,py,go,rs,c,cpp,cc,h,hpp,swift,tf,yml,yaml,json,sh}"
---

# Security Standards — OWASP Top 10 Enforcement

## Mandatory for ALL Code — Every Language

### A01: Broken Access Control
- Every API endpoint authenticated by default — explicit opt-out requires justification comment
- Authorization check BEFORE data fetch — never fetch then filter
- Only return the minimum data needed (principle of least privilege)
- Use allowlists over denylists for permission checks

### A02: Cryptographic Failures
- Never use MD5 or SHA-1 for hashing — use bcrypt/argon2 for passwords, SHA-256+ for integrity
- TLS 1.2 minimum for all connections; TLS 1.3 preferred
- Encrypt sensitive data at rest
- Never transmit secrets in URLs or query parameters
- JWT signing: RS256 or ES256 — never HS256 with shared secrets across services

### A03: Injection
- **SQL**: Always use parameterized queries — never string concatenation
- **XSS**: Escape all user content rendered in HTML; use framework auto-escaping
- **Command**: Never pass user input to shell commands — use subprocess with argument lists
- **Prompt**: Validate and sanitize user input before inserting into LLM prompts
- **Log**: Never interpolate user data directly into log format strings

### A04: Insecure Design
- Rate-limit all public-facing endpoints
- Require re-authentication for sensitive operations (password change, delete account)
- Validate business logic invariants server-side — never trust client-side validation alone

### A05: Security Misconfiguration
- Never expose stack traces or internal error details to clients
- Disable debug endpoints in production
- Set restrictive CORS policies (no wildcard `*` in production)
- Add security headers: `Content-Security-Policy`, `X-Content-Type-Options`, `Strict-Transport-Security`

### A06: Vulnerable Components
- Pin dependency versions in production
- Run dependency audit regularly (`npm audit`, `pip audit`, `cargo audit`, `govulncheck`)
- No dependencies from abandoned or untrusted sources

### A07: Authentication Failures
- Enforce strong session management — rotate session tokens on auth events
- Set token expiry (short-lived access tokens, longer refresh tokens)
- Never reveal whether a user exists via error messages (use generic auth failure messages)

### A08: Data Integrity Failures
- Validate all deserialized data — never trust serialized input blindly
- Never use `eval()`, `exec()`, or dynamic code execution on untrusted data
- Verify checksums or signatures on critical data transfers

### A09: Logging & Monitoring Failures
- Log all authentication events (login, logout, failure, lockout)
- Never log PII, passwords, tokens, or secrets
- Use structured logging with correlation IDs
- Log at appropriate severity levels

### A10: Server-Side Request Forgery (SSRF)
- Validate and allowlist all outbound URLs constructed from user input
- Block requests to internal/private network ranges from user-controlled URLs
- Use URL parsing libraries to prevent bypass via encoding tricks

## Secret Management
- Zero hardcoded secrets — always use environment variables or a secret manager
- Never commit `.env` files, private keys, or API tokens
- Use `.env.example` with placeholder values for documentation
- Rotate secrets regularly; treat any leaked secret as compromised immediately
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
