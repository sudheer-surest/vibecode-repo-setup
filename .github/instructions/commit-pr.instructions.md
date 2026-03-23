---
applyTo: "**/*.{java,ts,tsx,py,tf,yml,yaml,sh,md}"
---

# Git, Commits & PR Standards

## Branch Naming
```
feature/PROJ-123-add-user-authentication
fix/PROJ-456-fix-token-expiry-bug
chore/PROJ-789-update-dependencies
release/v1.2.0
hotfix/PROJ-999-critical-auth-bypass
```
- PROJ-NNN: always include Jira ticket ID
- kebab-case for descriptions
- Never commit directly to `main` or `release/*`

## Conventional Commits
```
<type>(optional-scope): <short summary>

[optional body]

[optional footer: BREAKING CHANGE, Closes PROJ-NNN]
```

### Types
| Type | When |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `test` | Adding/updating tests |
| `refactor` | Code change without feature/fix |
| `perf` | Performance improvement |
| `docs` | Documentation only |
| `chore` | Dependency updates, build changes |
| `ci` | CI/CD pipeline changes |
| `build` | Build system changes |
| `revert` | Revert a previous commit |

### Examples
```
feat(auth): add TOTP MFA enrollment flow

Implements RFC 6238 TOTP via AWS Cognito TOTP MFA.
Includes QR code generation and verification endpoints.

Closes PROJ-234

---

fix(user-service): prevent cross-tenant user enumeration

Query now always includes tenant_id predicate preventing
potential data leak via timing attacks on user existence.

Closes PROJ-456
SECURITY: CVE exposure fixed
```

## PR Requirements
- Title: `PROJ-NNN: Brief description matching Jira ticket`
- Must include: description of change, type of change, testing done, screenshots (UI changes)
- All CI checks green before merge
- At least 1 approval from code owner
- No unresolved review comments
- CHANGELOG.md updated for user-visible changes
- ADR created for significant technical decisions

## PR Description Template
```markdown
## Summary
<!-- Describe what this PR does and why -->

## Changes
- [ ] Feature/fix description
- [ ] Tests added/updated

## Type of Change
- [ ] Bug fix (non-breaking)
- [ ] New feature (non-breaking)
- [ ] Breaking change
- [ ] Security fix

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Contract tests pass (if service boundary changed)
- [ ] Tested locally

## Jira
Closes PROJ-NNN
```
