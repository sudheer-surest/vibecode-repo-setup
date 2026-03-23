---
applyTo: "services/**/src/test/**/*IT.java,services/**/src/test/**/*IntegrationTest.java"
---

# Integration Testing — Java Services

## Philosophy
Integration tests verify that multiple layers work together: controller → service → repository → database.
They run against real infrastructure (PostgreSQL, Redis, SQS) via Testcontainers.

## Tooling
- **Spring Boot Test** (`@SpringBootTest`) with `RANDOM_PORT`
- **Testcontainers** for PostgreSQL, Redis, LocalStack (AWS)
- **RestAssured** for HTTP assertions against the running server
- **WireMock** for mocking external HTTP services (not Testcontainers)
- **Flyway**: migrations run automatically before tests

## Base Integration Test Class
```java
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@ActiveProfiles("integration-test")
@Testcontainers
public abstract class BaseIntegrationTest {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine")
        .withDatabaseName("saas_test")
        .withUsername("test")
        .withPassword("test")
        .withReuse(true); // Reuse across test classes (faster)

    @Container
    static GenericContainer<?> redis = new GenericContainer<>("redis:7-alpine")
        .withExposedPorts(6379)
        .withReuse(true);

    @Container
    static LocalStackContainer localstack = new LocalStackContainer(DockerImageName.parse("localstack/localstack:3"))
        .withServices(SQS, SNS, S3, SECRETS_MANAGER)
        .withReuse(true);

    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
        registry.add("spring.redis.host", redis::getHost);
        registry.add("spring.redis.port", () -> redis.getMappedPort(6379));
        registry.add("aws.endpoint", localstack::getEndpoint);
    }

    @LocalServerPort
    protected int port;

    @Autowired
    protected JdbcTemplate jdbcTemplate;

    @BeforeEach
    void cleanDatabase() {
        // Clean between tests — order matters (FK constraints)
        jdbcTemplate.execute("TRUNCATE TABLE users, tenants RESTART IDENTITY CASCADE");
    }

    protected RequestSpecification givenAuthenticatedAs(String tenantId, String userId) {
        return RestAssured.given()
            .port(port)
            .header("Authorization", "Bearer " + generateTestJwt(tenantId, userId))
            .contentType(ContentType.JSON);
    }
}
```

## Integration Test Pattern
```java
class UserControllerIT extends BaseIntegrationTest {

    @Test
    @DisplayName("POST /api/v1/users creates user and returns 201")
    void should_createUser_when_validRequest() {
        var request = """
            {
                "email": "integration@test.com",
                "firstName": "Test",
                "lastName": "User"
            }
            """;

        givenAuthenticatedAs("tenant-1", "admin-user")
            .body(request)
        .when()
            .post("/api/v1/users")
        .then()
            .statusCode(201)
            .body("id", notNullValue())
            .body("email", equalTo("integration@test.com"))
            .body("tenantId", equalTo("tenant-1")); // Verify tenant isolation

        // Verify DB state directly
        var count = jdbcTemplate.queryForObject(
            "SELECT COUNT(*) FROM users WHERE email = ? AND tenant_id = ?",
            Long.class, "integration@test.com", "tenant-1"
        );
        assertThat(count).isEqualTo(1);
    }

    @Test
    @DisplayName("GET /api/v1/users does not return users from other tenants")
    void should_notReturnCrossTenantData() {
        // Setup: user in tenant-2
        jdbcTemplate.update("INSERT INTO users (email, tenant_id) VALUES (?, ?)",
            "other-tenant@test.com", "tenant-2");

        givenAuthenticatedAs("tenant-1", "user-1")
        .when()
            .get("/api/v1/users")
        .then()
            .statusCode(200)
            .body("users", not(hasItem(hasEntry("email", "other-tenant@test.com"))));
    }
}
```

## AWS Integration (LocalStack)
```java
@Test
void should_publishEventToSQS_when_userCreated() {
    // Given: SQS queue created
    var queueUrl = sqsClient.createQueue(b -> b.queueName("user-events")).queueUrl();

    // When: create user via API
    givenAuthenticatedAs("tenant-1", "admin")
        .body(createUserRequest())
        .post("/api/v1/users")
        .then().statusCode(201);

    // Then: message on SQS
    await().atMost(5, SECONDS).untilAsserted(() -> {
        var messages = sqsClient.receiveMessage(b -> b.queueUrl(queueUrl)).messages();
        assertThat(messages).hasSize(1);
        var event = objectMapper.readValue(messages.get(0).body(), UserCreatedEvent.class);
        assertThat(event.tenantId()).isEqualTo("tenant-1");
    });
}
```

## WireMock for External Services
```java
@WireMockTest(httpPort = 8090)
class BillingServiceIT extends BaseIntegrationTest {

    @Test
    void should_callStripeOnSubscriptionCreate() {
        // Stub external Stripe API
        stubFor(post(urlEqualTo("/v1/customers"))
            .willReturn(okJson("""
                {"id": "cus_test123", "email": "user@test.com"}
                """)));

        // Call our endpoint
        givenAuthenticatedAs("tenant-1", "admin")
            .body(subscriptionRequest())
            .post("/api/v1/subscriptions")
            .then().statusCode(201);

        // Verify Stripe was called
        verify(postRequestedFor(urlEqualTo("/v1/customers")));
    }
}
```

## Performance & Configuration
- `@Testcontainers` with `withReuse(true)` — containers persist across test classes in same JVM run
- Parallel test execution: `junit.jupiter.execution.parallel.enabled=true` (except DB tests — use `@ResourceLock`)
- Integration tests: `*IT.java` suffix, run in separate Gradle task `integrationTest`
- Target: full integration test suite < 5 minutes in CI
