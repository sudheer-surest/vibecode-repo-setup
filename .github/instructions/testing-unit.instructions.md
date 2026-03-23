---
applyTo: "**/*Test.java,**/*Tests.java,**/test/**/*.java"
---

# Unit Testing — Java / Spring Boot Standards

## Philosophy: TDD Red-Green-Refactor
1. **RED**: Write a failing test that describes the desired behavior
2. **GREEN**: Write the minimum production code to make it pass
3. **REFACTOR**: Clean up without breaking tests

Never write production code without a failing test first.

## Tooling
- JUnit 5 (Jupiter) — no JUnit 4
- Mockito 5.x — `@ExtendWith(MockitoExtension.class)` (not `@SpringBootTest` for unit tests)
- AssertJ for fluent assertions — never JUnit assertions (`assertEquals`)
- ArchUnit for architecture rule enforcement
- JaCoCo for coverage: gates at 80% line, 70% branch

## Test Structure & Naming

### Test Class Structure
```java
@ExtendWith(MockitoExtension.class)
class CreateUserUseCaseTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private EventPublisher eventPublisher;

    @InjectMocks  // OK here — test-only context
    private CreateUserUseCase sut; // "sut" = system under test

    @Nested
    @DisplayName("when input is valid")
    class WhenInputValid {

        @Test
        @DisplayName("should create user and publish domain event")
        void should_createUserAndPublishEvent_when_inputIsValid() {
            // given
            var command = CreateUserCommand.builder()
                .email("user@example.com")
                .tenantId(TenantId.of("tenant-1"))
                .build();
            var savedUser = User.builder().id(UserId.generate()).email(command.email()).build();
            given(userRepository.save(any())).willReturn(savedUser);

            // when
            var result = sut.execute(command);

            // then
            assertThat(result).isSuccess();
            assertThat(result.get().email()).isEqualTo("user@example.com");
            then(eventPublisher).should().publish(any(UserCreatedEvent.class));
        }
    }

    @Nested
    @DisplayName("when email already exists")
    class WhenEmailExists {

        @Test
        @DisplayName("should return AlreadyExists error")
        void should_returnAlreadyExistsError_when_emailAlreadyRegistered() {
            // given
            given(userRepository.existsByEmail(any())).willReturn(true);

            // when
            var result = sut.execute(validCommand());

            // then
            assertThat(result).isFailure();
            assertThat(result.getCause()).isInstanceOf(UserError.AlreadyExists.class);
            then(userRepository).should(never()).save(any());
        }
    }
}
```

### Naming Convention
- Method: `should_[expectedBehavior]_when_[condition]()`
- Class: matches production class + `Test` suffix
- Test classes in same package as production class (different source root)

## Test Boundaries
- **Unit tests**: test ONE class in isolation — mock ALL dependencies
- No Spring context (`@SpringBootTest`) in unit tests — that's integration testing
- No real I/O: no database, no HTTP, no file system, no random
- Fast: each unit test must complete < 100ms

## AssertJ Best Practices
```java
// ✅ Fluent, readable
assertThat(users)
    .hasSize(2)
    .extracting(User::email)
    .containsExactlyInAnyOrder("a@example.com", "b@example.com");

// ✅ Soft assertions for multiple checks
assertSoftly(softly -> {
    softly.assertThat(user.email()).isEqualTo("user@example.com");
    softly.assertThat(user.tenantId()).isEqualTo(TenantId.of("tenant-1"));
    softly.assertThat(user.isActive()).isTrue();
});

// ❌ Never use bare JUnit assertions
assertEquals("user@example.com", user.email());
```

## Architecture Tests (ArchUnit)
```java
@AnalyzeClasses(packages = "com.saas")
class ArchitectureTest {

    @ArchTest
    static final ArchRule domain_should_not_depend_on_spring =
        noClasses().that().resideInAPackage("..domain..")
            .should().dependOnClassesThat()
            .resideInAPackage("org.springframework..");

    @ArchTest
    static final ArchRule controllers_should_only_call_use_cases =
        classes().that().areAnnotatedWith(RestController.class)
            .should().onlyDependOnClassesThat()
            .resideInAnyPackage("..port.in..", "..domain.model..", "java..", "org.springframework..");

    @ArchTest
    static final ArchRule no_field_injection =
        noFields().should().beAnnotatedWith(Autowired.class);
}
```

## Test Data Builders
```java
// Use builder pattern for test data — never constructor sprawl
public class UserTestDataBuilder {
    private UserId id = UserId.generate();
    private String email = "test@example.com";
    private TenantId tenantId = TenantId.of("test-tenant");

    public static UserTestDataBuilder aUser() { return new UserTestDataBuilder(); }
    public UserTestDataBuilder withEmail(String email) { this.email = email; return this; }
    public User build() { return new User(id, email, tenantId); }
}
// Usage: aUser().withEmail("admin@test.com").build()
```

## What NOT to Test
- Spring wiring (`@Autowired` works) — that's the framework's job
- Trivial getters/setters unless they have logic
- Private methods directly — test through public API
- Framework code (JPA, Spring Security built-ins)
