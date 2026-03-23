---
applyTo: "services/*/src/**/*.java,services/*/src/**/*.kt"
---

# Backend Java Service — Coding Standards

## Project & Build
- Java 21 LTS — use records, sealed interfaces, pattern matching, virtual threads where appropriate
- Spring Boot 3.3+ with Spring Cloud 2023.x
- Build tool: Gradle 8.x (Kotlin DSL) — never Maven unless legacy module
- Dependency management: Spring BOM + explicit versions for non-Spring deps
- No `lombok` — use Java records for DTOs, explicit constructors for domain entities

## Architecture: Hexagonal (Ports & Adapters)

Every service follows strict hexagonal layering:

```
src/main/java/com/saas/{service}/
├── domain/
│   ├── model/          # Pure domain entities (no Spring annotations)
│   ├── port/
│   │   ├── in/         # Use case interfaces (driving ports)
│   │   └── out/        # Repository/external interfaces (driven ports)
│   └── service/        # Domain services implementing use case ports
├── application/
│   └── usecase/        # Application services orchestrating domain + ports
├── adapter/
│   ├── in/
│   │   ├── web/        # @RestController classes (thin — delegate to use cases)
│   │   └── messaging/  # SQS/SNS message listeners
│   └── out/
│       ├── persistence/ # JPA repositories, @Entity classes
│       ├── messaging/   # SQS/SNS senders
│       └── external/   # HTTP clients to other services
└── config/             # Spring @Configuration classes only
```

## Dependency Injection
- Always constructor injection — never `@Autowired` on fields
- Use `@RequiredArgsConstructor` only if lombok is allowed (it isn't — use explicit constructors)
- Inject interfaces (ports), never concrete implementations in domain layer

```java
// CORRECT
@Service
public class CreateUserUseCase implements CreateUserPort {
    private final UserRepository userRepository;
    private final EventPublisher eventPublisher;

    public CreateUserUseCase(UserRepository userRepository, EventPublisher eventPublisher) {
        this.userRepository = userRepository;
        this.eventPublisher = eventPublisher;
    }
}

// WRONG — never do this
@Service
public class CreateUserUseCase {
    @Autowired
    private UserRepository userRepository; // ❌
}
```

## Domain Model Rules
- Domain entities: plain Java classes — NO Spring annotations, NO JPA annotations
- Use Value Objects for identifiers: `UserId`, `TenantId` (wrap primitives)
- Rich domain model: behavior belongs in entities, not services
- Sealed interfaces for domain errors:

```java
public sealed interface UserError permits UserError.NotFound, UserError.AlreadyExists, UserError.InvalidEmail {
    record NotFound(UserId id) implements UserError {}
    record AlreadyExists(String email) implements UserError {}
    record InvalidEmail(String email, String reason) implements UserError {}
}
```

## API Controllers (Adapter Layer)
- Controllers are THIN — validate input, call use case, map to response, return
- Use records for request/response DTOs in the adapter layer
- Always annotate with `@Validated` on the class and JSR-380 on request bodies
- Always include OpenAPI 3.1 annotations (`@Operation`, `@ApiResponse`, `@Tag`)

```java
@RestController
@RequestMapping("/api/v1/users")
@Tag(name = "Users", description = "User management")
@Validated
public class UserController {

    private final CreateUserPort createUser;

    public UserController(CreateUserPort createUser) {
        this.createUser = createUser;
    }

    @PostMapping
    @Operation(summary = "Create a new user")
    @ApiResponse(responseCode = "201", description = "User created")
    @ApiResponse(responseCode = "422", description = "Validation error")
    public ResponseEntity<UserResponse> createUser(
            @Valid @RequestBody CreateUserRequest request,
            @RequestAttribute("tenantId") TenantId tenantId) {
        return createUser.execute(request.toDomain(tenantId))
                .map(user -> ResponseEntity.status(201).body(UserResponse.from(user)))
                .getOrElseThrow(error -> mapError(error));
    }
}
```

## Multi-tenancy
- Extract `tenantId` from JWT via `TenantContextFilter` — stored in `TenantContext` (ThreadLocal)
- ALL repository queries MUST include `tenantId` predicate
- Validate tenant ownership on every resource access:

```java
public User getUser(UserId userId, TenantId tenantId) {
    return userRepository.findByIdAndTenantId(userId, tenantId)
        .orElseThrow(() -> new UserError.NotFound(userId));
}
```

## Error Handling
- Use `@RestControllerAdvice` with a central `GlobalExceptionHandler`
- Return RFC 7807 Problem Details (`application/problem+json`)
- Map domain errors to HTTP status codes in the adapter layer only
- Never expose internal stack traces or system info to clients

## Database & JPA
- Flyway for all schema changes — NEVER `ddl-auto=create` or `update` in non-dev
- JPA entities in `adapter/out/persistence/` — never in domain layer
- Use Spring Data JPA repositories; complex queries use `@Query` with JPQL (never native SQL string concat)
- Always include `@CreatedDate`, `@LastModifiedDate`, `@TenantId` on all entities
- Soft deletes where audit trail required: `deleted_at` timestamp column

## Logging
- Use SLF4J only — never `System.out.println`
- Structured JSON via Logback + logstash-logback-encoder
- Always include MDC context: `traceId`, `tenantId`, `userId`
- Never log passwords, tokens, PII, or full request bodies

```java
log.info("User created", kv("userId", user.id()), kv("tenantId", tenantId));
// NOT: log.info("User created: " + user.id()); ❌
```

## Security
- All endpoints require authentication by default — opt-out with `@PermitAll`
- Rate limiting via Spring Cloud Gateway — do NOT implement per-service
- Input validation at controller boundary via Bean Validation
- CORS configured centrally in api-gateway — not per-service
- Secrets via AWS Secrets Manager + Spring Cloud AWS — never application.properties

## Testing Requirements
- See `testing-unit.instructions.md` and `testing-integration.instructions.md`
- Follow TDD: write failing test first, then implement
