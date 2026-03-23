---
name: implement
description: Guided implementation workflow with iterative development
mode: ask
---

Implement the following feature or change using an iterative approach.

**What to implement:** ${input:description}

---

## Implementation Steps

### 1. Research

- Search the codebase for related existing code
- Identify the files and modules that need changes
- Understand existing patterns and conventions

### 2. Plan

- List the specific changes needed (files to create/modify)
- Identify the order of implementation
- Note any dependencies or prerequisites

### 3. Write Tests First (TDD)

- Write a failing test for the first behavior
- Confirm the test fails for the right reason

### 4. Implement

- Write the minimum code to pass the test
- Follow existing code patterns and conventions
- Handle errors explicitly
- Validate inputs at boundaries

### 5. Refactor

- Clean up duplication
- Improve naming
- Ensure all tests still pass

### 6. Verify

- Run all tests
- Check for lint errors
- Review the diff for completeness

## Checklist

- [ ] Tests written and passing
- [ ] Error handling is explicit
- [ ] Input validation at boundaries
- [ ] No hardcoded secrets or config
- [ ] Follows existing code conventions
- [ ] Documentation updated if needed
