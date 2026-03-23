---
applyTo: "services/auth-service/**/*.java"
---

# Auth Service — Coding Standards

## Overview
The auth-service is the identity gateway. It integrates AWS Cognito as the Identity Provider
and issues internal JWT tokens enriched with tenantId and role claims for downstream services.

## Responsibilities
- User registration, login, logout, MFA, password reset
- OAuth2 / OIDC flows (Cognito hosted UI integration)
- Token issuance: exchange Cognito token → internal JWT with tenantId + roles
- Session management (Redis-backed)
- Tenant provisioning on sign-up

## Spring Security Configuration

### OAuth2 Resource Server
```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(s -> s.sessionCreationPolicy(STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/v1/auth/login", "/api/v1/auth/register",
                                 "/api/v1/auth/refresh", "/actuator/health").permitAll()
                .anyRequest().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter()))
            )
            .build();
    }
}
```

### JWT Claims — Internal Token Structure
```json
{
  "sub": "user-uuid",
  "tenantId": "tenant-uuid",
  "roles": ["ROLE_USER", "ROLE_ADMIN"],
  "email": "user@example.com",
  "iat": 1710000000,
  "exp": 1710003600,
  "iss": "https://auth.saas.internal"
}
```

## Token Security Rules
- Access tokens: 15-minute expiry — short-lived, non-refreshable directly
- Refresh tokens: 7-day expiry, stored in Redis, revocable
- Token rotation on every refresh — invalidate old refresh token immediately
- Revocation list in Redis (blocklist for logged-out or compromised tokens)
- Sign tokens with RSA-256 (private key in Secrets Manager, public key distributed via JWKS endpoint)

## Password & Credential Standards
- Delegate hash to Cognito — never implement custom password hashing
- Enforce Cognito password policy: min 12 chars, upper + lower + number + symbol
- Account lockout: 5 failed attempts → 15-minute lockout (Cognito advanced security)
- MFA: TOTP required for admin roles, optional for users
- Breached password check via Cognito advanced security features

## Tenant Context
- TenantId extracted from Cognito custom attribute `custom:tenantId`
- Embedded in all issued internal JWTs
- `TenantContextFilter` stores in `TenantContext` (ThreadLocal) for downstream use
- Multi-tenant user creation: validate tenant exists before provisioning user

```java
@Component
public class TenantContextFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth instanceof JwtAuthenticationToken jwtAuth) {
            String tenantId = jwtAuth.getToken().getClaimAsString("tenantId");
            if (tenantId == null) {
                response.sendError(403, "Missing tenantId claim");
                return;
            }
            TenantContext.set(TenantId.of(tenantId));
        }
        try {
            chain.doFilter(request, response);
        } finally {
            TenantContext.clear(); // CRITICAL: always clear after request
        }
    }
}
```

## Audit Logging
- Log all authentication events: login_success, login_failure, logout, token_refresh, mfa_success, mfa_failure
- Log all tenant provisioning events
- Never log passwords, tokens, codes, or PII beyond email for correlation
- Audit events published to SQS `auth-events` queue for SIEM ingestion

```java
// Structured audit log format
log.info("auth_event",
    kv("event", "login_success"),
    kv("userId", userId),
    kv("tenantId", tenantId),
    kv("ip", requestIp),
    kv("userAgent", sanitizedUserAgent)
);
```

## API Endpoints
```
POST /api/v1/auth/register          # New user + tenant provisioning
POST /api/v1/auth/login             # Cognito auth → internal JWT
POST /api/v1/auth/logout            # Revoke refresh token
POST /api/v1/auth/refresh           # Rotate access + refresh tokens
POST /api/v1/auth/mfa/enable        # Enable TOTP MFA
POST /api/v1/auth/mfa/verify        # Verify MFA code
POST /api/v1/auth/password/reset    # Initiate password reset (send email)
POST /api/v1/auth/password/confirm  # Confirm reset with code
GET  /api/v1/auth/.well-known/jwks.json  # Public keys for downstream verification
```

## Rate Limiting
- Login endpoint: 5 requests per minute per IP
- Registration: 3 requests per minute per IP
- Password reset: 3 requests per hour per email
- Implemented at api-gateway level using Redis token bucket

## Testing Requirements
- All token issuance/validation paths must have unit tests with mocked Cognito
- Integration tests: full login → refresh → logout flow with embedded Cognito (testcontainers-localstack)
- Security tests: expired tokens, tampered tokens, missing claims, cross-tenant token usage
