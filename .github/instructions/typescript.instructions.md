---
applyTo: "**/*.{ts,tsx,js,jsx}"
---

# TypeScript / JavaScript Coding Standards

## TypeScript Settings

- `strict: true` in `tsconfig.json` — no exceptions
- Zero `any` without `// reason: ...` justification comment
- Prefer `unknown` over `any` for untyped data
- Enable `noUncheckedIndexedAccess` for safer array/object access

## Style & Formatting

- Use `prettier` for formatting, `eslint` for linting
- Prefer `const` over `let`; never use `var`
- Use template literals over string concatenation
- Destructure objects and arrays at point of use

## Functions & Design

- Prefer named functions over anonymous for stack traces
- Arrow functions for callbacks and short expressions
- Max function length: 50 lines
- Prefer pure functions — minimize side effects
- Use early returns to reduce nesting

## Type Patterns

```typescript
// ✅ Explicit types, discriminated unions
type Result<T> =
  | { success: true; data: T }
  | { success: false; error: string };

interface UserCreate {
  email: string;
  name: string;
}

// ❌ Avoid: any, implicit types on public APIs
function processData(data: any) { ... }
```

## Error Handling

- Use typed error results or custom error classes — not just `throw`
- Always catch specific errors — never empty catch blocks
- Use `Error` subclasses with descriptive names
- Async functions: always handle promise rejections

## React (when applicable)

- Functional components only — no class components
- Custom hooks for reusable logic (prefix with `use`)
- Memoize expensive computations with `useMemo` / `useCallback` when profiled
- Props interface defined above component
- Co-locate component, styles, and tests

## Node.js (when applicable)

- Use ES modules (`import/export`) over CommonJS (`require`)
- Environment variables via `process.env` validated at startup
- Use `zod` or `joi` for runtime input validation at API boundaries
- Structured JSON logging (no `console.log` in production)

## Testing

- Framework: `vitest`, `jest`, or framework-specific (e.g., Testing Library for React)
- Test file naming: `*.test.ts` or `*.spec.ts`, co-located with source
- Use `msw` for API mocking in tests
- Test behavior, not implementation details

## Package Management

- Lock files committed (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`)
- Pin exact versions for production dependencies
- Regularly run `npm audit` / `pnpm audit`

## Anti-Patterns to Avoid

- `any` without justification
- `as` type assertions to silence errors — fix the types instead
- Nested ternaries (use early returns or `if/else`)
- `==` loose equality — always use `===`
- Mutation of function parameters
- `dangerouslySetInnerHTML` without sanitization
