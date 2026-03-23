---
applyTo: "**/*.{test,spec}.*,**/*_test.*,**/*Test.*,**/*Tests.*,**/test/**/*,**/tests/**/*,**/spec/**/*"
---

# Universal Testing Standards

## Philosophy: TDD Red-Green-Refactor

1. **RED**: Write a failing test that describes the desired behavior
2. **GREEN**: Write the minimum production code to make it pass
3. **REFACTOR**: Clean up without breaking tests
   Never write production code without a failing test first.

## Test Structure (Arrange-Act-Assert)

Every test follows three phases:

- **Arrange** (Given): Set up preconditions and inputs
- **Act** (When): Execute the behavior under test
- **Assert** (Then): Verify the expected outcome

## Naming Convention

Test names must describe behavior, not implementation:

```
should_{expectedBehavior}_when_{condition}
```

Examples:

- `should_returnError_when_emailIsInvalid`
- `should_createUser_when_inputIsValid`
- `should_rateLimit_when_requestsExceedThreshold`

## Test Types

### Unit Tests

- Test a single function/class in isolation
- Mock all external dependencies
- Fast: <100ms per test
- No I/O (no database, no HTTP, no filesystem)
- Coverage gates: ≥80% line, ≥70% branch

### Integration Tests

- Test interactions between components (service + database, service + external API)
- Use real or containerized dependencies (Testcontainers, docker-compose)
- Test the contract, not every edge case (that's for unit tests)
- Include happy path and key error paths

### End-to-End Tests

- Test complete user workflows through the full stack
- Minimal set — cover critical paths only (login, core CRUD, checkout)
- Expect longer run times; run in CI, not on every save
- Use deterministic test data and cleanup

## Testing Pyramid

- Many unit tests (fast, cheap, focused)
- Fewer integration tests (real dependencies, contract verification)
- Fewest e2e tests (full stack, critical paths only)

## Test Data

- Use factories or builders for test data — no hardcoded objects scattered across tests
- Each test creates its own data — no shared mutable test state
- Use descriptive variable names in tests (not `x`, `data`, `result`)
- Prefer realistic but minimal test data

## Mocking Rules

- Mock at boundaries (external services, databases, clocks, random)
- Don't mock what you own — test your own code with real implementations when possible
- Verify interactions only when the _call itself_ is the behavior (e.g., event published)
- Prefer fakes over mocks when behavior matters more than call verification

## Test Quality Checks

- Each test tests ONE behavior
- Tests are independent — run in any order, pass in isolation
- No logic in tests (no if/for/while) — tests should be boring
- Failed test message should tell you what broke without reading the test code
- No sleeping/polling — use deterministic waits or test hooks

## Framework Quick Reference

| Language   | Framework              | Mocking                     | Assertions               |
| ---------- | ---------------------- | --------------------------- | ------------------------ |
| Python     | pytest                 | pytest-mock / unittest.mock | assert / pytest matchers |
| TypeScript | vitest / jest          | msw / vi.mock               | expect()                 |
| Java       | JUnit 5                | Mockito                     | AssertJ                  |
| Go         | testing                | testify/mock or hand-rolled | testify/assert or stdlib |
| Rust       | #[test]                | mockall                     | assert_eq!, assert!      |
| Swift      | XCTest / Swift Testing | protocol mocks              | XCTAssert\*              |
