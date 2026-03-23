---
applyTo: "**/*.{java,kt}"
---

# Java / Kotlin Coding Standards

## Java Version

- Target Java 17+ (LTS); prefer Java 21 for new projects
- Use modern features: records, sealed classes, pattern matching, text blocks, virtual threads

## Style & Formatting

- Follow Google Java Style Guide or project-configured formatter
- Max line length: 120 characters
- Use `var` for local variables when the type is obvious from the right-hand side
- Prefer records for immutable data carriers

## Dependency Injection

- Always constructor injection — never field injection (`@Autowired` on fields)
- Use `final` fields for injected dependencies
- Keep constructors focused — many parameters signals the class does too much

```java
// ✅ Constructor injection with final fields
public class UserService {
    private final UserRepository userRepository;
    private final EventPublisher eventPublisher;

    public UserService(UserRepository userRepository, EventPublisher eventPublisher) {
        this.userRepository = userRepository;
        this.eventPublisher = eventPublisher;
    }
}

// ❌ Field injection — untestable, hides dependencies
public class UserService {
    @Autowired private UserRepository userRepository;
}
```

## Error Handling

- Use specific exception types — never catch `Exception` or `Throwable` broadly
- Create domain-specific exception classes
- Use `Optional` for values that may be absent — never return `null` from public methods
- Log exceptions with full stack trace at the point of handling

## Patterns

- Use `Optional` instead of nullable returns
- Use `Stream` API for collection transformations — but keep pipelines readable (max 5 operations)
- Use `sealed` interfaces for domain variants (error types, command types)
- Records for DTOs and value objects

## Kotlin (when applicable)

- Use data classes for DTOs
- Prefer `val` over `var`
- Use `when` exhaustively with sealed classes
- Use coroutines for async operations
- Null safety: leverage Kotlin's type system — no `!!` without justification

## Testing

- Framework: JUnit 5 (Jupiter) — no JUnit 4
- Mocking: Mockito 5.x with `@ExtendWith(MockitoExtension.class)`
- Assertions: AssertJ — not JUnit assertions
- Integration: Testcontainers for database and infrastructure tests
- Coverage: JaCoCo ≥80% line, ≥70% branch
- Test naming: `should_{behavior}_when_{condition}`

## Architecture

- Hexagonal / clean architecture for services
- Domain logic in POJOs — no framework annotations in domain layer
- Ports (interfaces) define boundaries; adapters implement them
- Package by feature, not by layer

## Anti-Patterns to Avoid

- Field injection
- Catching generic `Exception`
- Returning `null` from public methods (use `Optional`)
- God classes (>500 lines)
- Static mutable state
- Business logic in controllers/handlers
