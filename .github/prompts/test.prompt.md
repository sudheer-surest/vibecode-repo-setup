---
name: test
description: Generate tests for a module, function, or feature
mode: ask
---

Generate comprehensive tests for the following code or feature.

**Target:** ${input:targetDescription}

---

## Test Generation Steps

### 1. Analyze the Target

- Read the code to understand behavior and contracts
- Identify inputs, outputs, side effects, and dependencies
- Map edge cases and error conditions

### 2. Generate Unit Tests

For each public function/method:

- Happy path (valid inputs → expected output)
- Edge cases (empty input, boundary values, null/nil/None)
- Error paths (invalid input → appropriate error)
- Side effects (verify interactions with dependencies)

### 3. Generate Integration Tests (if applicable)

- Test interaction between components
- Test with real or containerized dependencies
- Verify error propagation across boundaries

### 4. Test Structure

Every test follows Arrange-Act-Assert:

```
// Arrange (Given): Set up preconditions
// Act (When): Execute the behavior
// Assert (Then): Verify the outcome
```

### 5. Naming Convention

```
should_{expectedBehavior}_when_{condition}
```

## Output

For each test:

- Test name describing the behavior
- Complete test code ready to run
- Any required mocks or fixtures
- Explanation of what the test verifies
