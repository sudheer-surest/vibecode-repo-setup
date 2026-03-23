---
name: refactor
description: Analyze code for improvement opportunities and execute refactoring
mode: ask
---

Analyze and refactor the following code or module.

**Target:** ${input:targetDescription}

---

## Refactoring Workflow

### 1. Assess Current State

- Read the target code thoroughly
- Measure: lines of code, function lengths, complexity
- Check test coverage (refactoring without tests is risky)
- Identify code smells

### 2. Identify Improvements

Look for:

- **Duplication** → Extract shared function
- **Long functions** (>50 lines) → Extract Method
- **Deep nesting** (>3 levels) → Early returns, Extract Method
- **Large classes** (>500 lines) → Split by responsibility
- **Dead code** → Remove
- **Poor naming** → Rename to reveal intent
- **Primitive obsession** → Value objects

### 3. Plan Changes

| #   | Refactoring   | Risk   | Impact          |
| --- | ------------- | ------ | --------------- |
| 1   | {description} | Low    | {what improves} |
| 2   | {description} | Medium | {what improves} |

### 4. Execute

For each step:

1. Apply one refactoring
2. Run all tests
3. If green → proceed
4. If red → revert and investigate

### 5. Compare

| Metric                | Before | After |
| --------------------- | ------ | ----- |
| Lines of code         |        |       |
| Max function length   |        |       |
| Cyclomatic complexity |        |       |
| Duplication           |        |       |

## Rules

- Never refactor without passing tests as safety net
- One logical change per step
- Don't change behavior — only structure
- If coverage is too low, write characterization tests first
