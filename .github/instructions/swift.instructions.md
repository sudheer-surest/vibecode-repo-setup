---
applyTo: "**/*.swift"
---

# Swift Coding Standards

## Style & Formatting

- Follow the Swift API Design Guidelines
- Use SwiftLint with a project `.swiftlint.yml` configuration
- Max line length: 120 characters
- Max function length: 50 lines

## Naming

- Types and protocols: `PascalCase`
- Functions, variables, properties: `camelCase`
- Boolean properties: read as assertions (`isEmpty`, `hasPermission`, `canDelete`)
- Protocol names: capabilities as `-able`/`-ible` (e.g., `Encodable`), roles as nouns (e.g., `Collection`)

## Optionals & Safety

- Prefer `guard let` / `if let` for optional unwrapping
- Never force-unwrap (`!`) without a documented invariant
- Use `nil` coalescing (`??`) for defaults
- Use optional chaining for safe property access

```swift
// ✅ Safe unwrapping
guard let user = findUser(by: id) else {
    throw UserError.notFound(id)
}

// ❌ Force unwrap — crashes at runtime
let user = findUser(by: id)!
```

## Error Handling

- Use `throws` / `Result<T, Error>` for fallible operations
- Define domain-specific error enums conforming to `Error`
- Use `do-catch` with specific error patterns — not generic catches
- Use `defer` for cleanup (closing files, releasing resources)

```swift
enum UserError: Error {
    case notFound(String)
    case invalidEmail
    case unauthorized
}

func createUser(_ input: UserCreate) throws -> User {
    guard input.email.contains("@") else {
        throw UserError.invalidEmail
    }
    return try repository.save(input)
}
```

## Protocols & Design

- Program to protocols, not concrete types
- Use protocol extensions for default implementations
- Prefer composition (protocol conformance) over inheritance
- Use `struct` by default — only `class` when reference semantics are needed
- Mark classes `final` unless designed for inheritance

## Concurrency

- Use Swift Concurrency (`async/await`, `Task`, `Actor`) — not completion handlers for new code
- Use `@Sendable` and `Sendable` conformance for thread-safe types
- Use actors for shared mutable state
- Prefer structured concurrency (`TaskGroup`) over detached tasks

## Testing

- Framework: XCTest or Swift Testing (`@Test` macro)
- Test naming: `test_behavior_when_condition`
- Use dependency injection for testability
- Mock protocols, not concrete classes
- Use `XCTAssertEqual`, `XCTAssertThrowsError`, `XCTAssertNil`

## SwiftUI (when applicable)

- Keep views small — extract subviews when a body exceeds ~30 lines
- Use `@State` for local state, `@Binding` for parent-controlled state
- Use `@Observable` (iOS 17+) or `@ObservedObject` for external state
- Preview with multiple configurations (light/dark, sizes, states)

## Anti-Patterns to Avoid

- Force unwrapping without documented invariant
- Massive view controllers / massive views
- Retain cycles — use `[weak self]` in closures that capture self
- Blocking the main thread with synchronous I/O
- Stringly-typed APIs — use enums and type-safe identifiers
