---
applyTo: "**/*"
---

# Git, Commits & PR Standards

## Branch Naming
```
feature/<ticket>-short-description
fix/<ticket>-short-description
chore/<ticket>-short-description
release/v1.2.0
hotfix/<ticket>-critical-description
```
- Include ticket/issue ID when available
- kebab-case for descriptions
- Never commit directly to `main` or `release/*`

## Conventional Commits
```
<type>(optional-scope): <short summary>

[optional body]

[optional footer: BREAKING CHANGE, Closes #NNN]
```

### Types
| Type | When |
|------|------|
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
feat(auth): add TOTP multi-factor enrollment flow

Implements RFC 6238 TOTP with QR code generation and verification.

Closes #234

---

fix(api): prevent unauthorized resource enumeration

Query now requires ownership check before returning data,
preventing timing-based existence detection.

Closes #456
```

## PR Requirements
- Title: concise description matching the change intent
- Must include: description of change, type of change, testing done
- All CI checks green before merge
- At least 1 approval from code owner
- No unresolved review comments
- CHANGELOG.md updated for user-visible changes
- ADR created for significant technical decisions

## PR Description Template
```markdown
## Summary
<!-- What this PR does and why -->

## Changes
- [ ] Description of change
- [ ] Tests added/updated

## Type of Change
- [ ] feat / fix / refactor / test / docs / chore

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass (if applicable)
- [ ] Manual testing done (describe)

## Checklist
- [ ] No hardcoded secrets
- [ ] Error handling is explicit
- [ ] Linting passes
- [ ] CHANGELOG updated (if user-facing)
```

## Commit Hygiene
- One logical change per commit
- Keep commits small and reviewable
- Squash WIP commits before PR
- Rebase onto target branch before merge (avoid merge commits when possible)
- Write commit messages for the future reader — explain *why*, not just *what*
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
