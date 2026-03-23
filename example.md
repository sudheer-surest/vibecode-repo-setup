# Example: Full Development Lifecycle with Copilot Agents

This walkthrough demonstrates how to build a **user registration API** from idea to production-ready code, using each agent at the right stage of the development lifecycle.

---

## Stage 1: Planning — `@planner`

> **When:** You have a feature idea and need to break it down into actionable work.

```
@planner

We need a user registration feature. Users should be able to sign up with
email and password, receive a verification email, and activate their account
by clicking a link. Rate-limit registration to prevent abuse.
```

**What the agent does:**

- Searches the codebase for existing user/auth code
- Decomposes the feature into epics and user stories
- Produces acceptance criteria in Given/When/Then format
- Estimates complexity and flags risks

**Example output (abbreviated):**

```markdown
## Epic 1: Core Registration

Story: As a new user, I want to register with email/password so I can create an account
Acceptance Criteria:
Given a valid email and password (≥8 chars, 1 uppercase, 1 number)
When I POST /api/v1/register
Then I receive 201 with a user object (no password in response)
And a verification email is sent

## Epic 2: Email Verification

Story: As a registered user, I want to verify my email so my account is activated
...

## Epic 3: Rate Limiting

Story: As a system operator, I want registration rate-limited so abuse is prevented
...

Technical Tasks:

- [ ] Backend: Create User domain model and repository
- [ ] Backend: POST /api/v1/register endpoint
- [ ] Backend: Email verification token generation and validation
- [ ] Backend: Rate limiter middleware (10 req/min per IP)
- [ ] Tests: Unit tests for registration logic, integration test for full flow
      Complexity: M | Risk: Low | Dependencies: Email service
```

---

## Stage 2: Architecture — `@architect`

> **When:** You need to design the system, define data flows, or make a significant technical decision.

```
@architect

Design the user registration system from the planner output above.
Include a sequence diagram for the registration flow and an ADR for
the email verification token strategy.
```

**What the agent does:**

- Designs the component architecture
- Creates Mermaid diagrams (C4, sequence)
- Writes an ADR for the token strategy decision
- Reviews for security boundaries and failure modes

**Example output (abbreviated):**

```mermaid
sequenceDiagram
  participant C as Client
  participant API as Registration API
  participant DB as Database
  participant Email as Email Service

  C->>API: POST /api/v1/register {email, password}
  API->>API: Validate input, hash password
  API->>DB: INSERT user (status=pending)
  API->>API: Generate verification token (signed JWT, 24h expiry)
  API->>Email: Send verification email with token link
  API-->>C: 201 Created {id, email, status: pending}

  Note over C,Email: User clicks verification link

  C->>API: GET /api/v1/verify?token=xxx
  API->>API: Validate JWT signature and expiry
  API->>DB: UPDATE user SET status=active
  API-->>C: 200 OK {message: "Account activated"}
```

```markdown
# 0002 — Use Signed JWT for Email Verification Tokens

## Status

Proposed

## Context

We need a mechanism for email verification tokens that is stateless,
tamper-proof, and expires automatically.

## Considered Options

1. Random token stored in database
2. Signed JWT with expiry claim
3. HMAC-signed token with timestamp

## Decision

Chosen option: "Signed JWT with expiry claim", because it requires no
database lookup for validation, is tamper-proof via RS256 signature,
and has built-in expiry via the `exp` claim.

## Consequences

### Positive

- Stateless verification — no token table needed
- Built-in expiry handling

### Negative

- Cannot revoke individual tokens (mitigated: short 24h expiry)
```

---

## Stage 3: Research — `@researcher`

> **When:** You need to understand the existing codebase before writing code.

```
@researcher

Before implementing user registration, research the codebase:
1. What password hashing library is already in use (if any)?
2. What patterns exist for input validation?
3. How are API responses currently structured?
4. Is there an existing email/notification service?
```

**What the agent does:**

- Systematically searches the codebase for patterns
- Maps existing conventions and dependencies
- Reports findings with specific file/line references
- Flags inconsistencies or gaps

**Example output (abbreviated):**

```markdown
## Research: Registration Implementation Context

### Findings

#### Password Hashing

- No existing password hashing found in codebase
- Recommendation: Use bcrypt (Python: `passlib`, Node: `bcrypt`, Java: Spring Security)

#### Input Validation

- Pattern found: Validation at controller layer using schema validation
- File: src/api/middleware/validate.ts — uses zod schemas
- Recommendation: Follow same pattern with a `registerSchema`

#### API Response Structure

- Standard envelope: `{ data: T, error: null }` on success
- Error format: `{ data: null, error: { code: string, message: string } }`
- File: src/api/types/response.ts

#### Email Service

- No existing email service found
- Will need to create one — consider abstracting behind an interface for testability

### Open Questions

- Which email provider should we use? (needs team decision)
```

---

## Stage 4: Test-Driven Development — `@tdd`

> **When:** You're ready to implement. Write tests first, then code.

```
@tdd

Implement the user registration use case following TDD.
Start with the domain validation logic:
- Email must be valid format
- Password must be ≥8 chars with 1 uppercase and 1 number
- Duplicate emails should return an error
```

**What the agent does:**

- Writes a failing test first (RED)
- Runs the test to confirm it fails correctly
- Implements the minimum code to pass (GREEN)
- Refactors while keeping tests green (REFACTOR)
- Repeats for each behavior

**Example cycle (Python/pytest):**

### RED — Write failing test

```python
# test_registration.py
def test_should_reject_registration_when_password_too_short():
    # given
    service = RegistrationService(user_repo=FakeUserRepo())
    command = RegisterCommand(email="user@example.com", password="Short1")

    # when / then
    with pytest.raises(ValidationError, match="at least 8 characters"):
        service.register(command)
```

```
$ pytest test_registration.py — FAILED (RegistrationService not found) ✅ correct failure
```

### GREEN — Minimum implementation

```python
# registration.py
@dataclass(frozen=True)
class RegisterCommand:
    email: str
    password: str

class RegistrationService:
    def __init__(self, user_repo):
        self.user_repo = user_repo

    def register(self, command: RegisterCommand) -> User:
        if len(command.password) < 8:
            raise ValidationError("Password must be at least 8 characters")
        # ... minimal implementation
```

```
$ pytest test_registration.py — PASSED ✅
```

### REFACTOR — Clean up, add next test, repeat

---

## Stage 5: Code Review — `@reviewer`

> **When:** Implementation is complete and you want a structured review before merging.

```
@reviewer

Review the user registration implementation in src/api/register.py
and src/domain/registration.py. Focus on security, error handling,
and adherence to project conventions.
```

**What the agent does:**

- Reviews correctness, security, performance, and maintainability
- Assigns severity to each finding (BLOCKER → NITPICK)
- Provides a confidence score
- Gives an overall verdict

**Example output (abbreviated):**

```markdown
## Code Review: User Registration

### Summary

Solid implementation following existing patterns. One security issue
with password hashing needs to be addressed before merge.

### Confidence: 4/5

### Findings

**BLOCKER: Password stored with single bcrypt round**
File: src/domain/registration.py:42
Issue: bcrypt rounds set to 4 — too low for production
Impact: Passwords crackable in seconds with modern hardware
Fix: Use minimum 12 rounds (default in most libraries)

**MAJOR: Missing rate limit on registration endpoint**
File: src/api/register.py:15
Issue: No rate limiting middleware applied
Impact: Endpoint vulnerable to credential stuffing / registration spam
Fix: Add rate_limit(10, per=timedelta(minutes=1)) decorator

**MINOR: Inconsistent error response format**
File: src/api/register.py:28
Issue: Returns plain string error instead of standard error envelope
Fix: Use `error_response(code="VALIDATION_ERROR", message=...)` helper

### What's Good

- Clean separation of domain logic from API layer
- Comprehensive input validation
- Tests cover happy path and edge cases

### Verdict

REQUEST CHANGES — Fix the bcrypt rounds (BLOCKER) before merge
```

---

## Stage 6: Security Audit — `@security`

> **When:** Before deploying any auth-related feature, or on any code handling sensitive data.

```
@security

Perform an OWASP Top 10 security review of the user registration
feature in src/api/register.py and src/domain/registration.py.
```

**What the agent does:**

- Checks each OWASP Top 10 category against the code
- Explains attack vectors, not just findings
- Provides fixes with code changes
- Writes security tests

**Example output (abbreviated):**

```markdown
## Security Finding: User Enumeration via Registration

Severity: MEDIUM
CWE: CWE-204: Observable Response Discrepancy
File: src/api/register.py:35
Attack Vector: Attacker registers with existing emails to discover
which emails have accounts (different error for "email taken"
vs "invalid input")
Impact: Email list harvesting for targeted phishing
Fix:

# Return same generic message for all registration failures

# Process in constant time regardless of whether email exists

return json_response(201, {"message": "If this email is valid, check your inbox"})
Test:
def test_should_return_same_response_for_existing_and_new_email():
resp_new = client.post("/register", json={"email": "new@test.com", ...})
resp_existing = client.post("/register", json={"email": "taken@test.com", ...})
assert resp_new.status_code == resp_existing.status_code
assert resp_new.json()["message"] == resp_existing.json()["message"]
```

---

## Stage 7: Refactoring — `@refactor`

> **When:** The feature works and is reviewed, but the code could be cleaner.

```
@refactor

The registration module in src/domain/registration.py has grown to
handle registration, validation, email sending, and token generation.
Suggest how to split it following single responsibility.
```

**What the agent does:**

- Identifies code smells (long functions, mixed responsibilities)
- Proposes specific refactorings with before/after
- Executes changes one step at a time, running tests between each
- Measures improvement

**Example output (abbreviated):**

```markdown
## Refactoring: Registration Module

### Assessment

- registration.py: 180 lines, 3 responsibilities mixed
- Test coverage: 92% (safe to refactor)

### Proposed Changes

| #   | Refactoring                           | Risk | Impact            |
| --- | ------------------------------------- | ---- | ----------------- |
| 1   | Extract PasswordValidator class       | Low  | SRP, reusable     |
| 2   | Extract EmailVerificationService      | Low  | SRP, testable     |
| 3   | RegistrationService orchestrates only | Low  | Clean composition |

### Execution

- [x] Step 1: Extract PasswordValidator — tests ✅
- [x] Step 2: Extract EmailVerificationService — tests ✅
- [x] Step 3: Simplify RegistrationService — tests ✅

### Metrics

| Metric                | Before        | After       |
| --------------------- | ------------- | ----------- |
| Max function length   | 45 lines      | 18 lines    |
| Classes in file       | 1 (god class) | 3 (focused) |
| Cyclomatic complexity | 12            | 4           |
```

---

## Stage 8: Documentation — `@docs`

> **When:** Feature is complete and merged — document it for the team.

```
@docs

Generate documentation for the user registration feature:
1. API endpoint documentation for POST /api/v1/register and GET /api/v1/verify
2. Update the project README with the new feature
3. Add inline documentation for the RegistrationService
```

**What the agent does:**

- Reads the code to generate accurate documentation
- Creates API docs with request/response examples
- Updates README and architecture docs
- Adds inline documentation where the logic isn't self-evident

**Example output (abbreviated):**

```markdown
## POST /api/v1/register

Register a new user account.

**Request:**
POST /api/v1/register
Content-Type: application/json

{
"email": "user@example.com",
"password": "SecurePass1"
}

**Success Response (201):**
{
"data": {
"id": "usr_abc123",
"email": "user@example.com",
"status": "pending_verification"
},
"error": null
}

**Error Response (422):**
{
"data": null,
"error": {
"code": "VALIDATION_ERROR",
"message": "Password must be at least 8 characters"
}
}

**Rate Limit:** 10 requests per minute per IP
**Authentication:** None (public endpoint)
```

---

## Lifecycle Summary

| Stage        | Agent         | Input              | Output                        |
| ------------ | ------------- | ------------------ | ----------------------------- |
| 1. Plan      | `@planner`    | Feature idea       | Epics, stories, tasks         |
| 2. Design    | `@architect`  | Stories + context  | Diagrams, ADRs, design        |
| 3. Research  | `@researcher` | Design + codebase  | Patterns, conventions, gaps   |
| 4. Implement | `@tdd`        | Stories + research | Tests + working code          |
| 5. Review    | `@reviewer`   | Implementation     | Findings, verdict             |
| 6. Secure    | `@security`   | Implementation     | Vulnerabilities, fixes        |
| 7. Refactor  | `@refactor`   | Working code       | Cleaner code, same behavior   |
| 8. Document  | `@docs`       | Final code         | API docs, README, inline docs |

Each agent can also be used independently at any time — you don't have to follow the full lifecycle for every change. Use `@tdd` for a quick bug fix, `@security` for a spot check, or `@researcher` when exploring unfamiliar code.
