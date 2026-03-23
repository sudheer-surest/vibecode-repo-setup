---
applyTo: "services/**/src/test/**/*ContractTest.java,services/**/src/test/**/*PactTest.java,apps/web/**/*.contract.test.ts"
---

# Contract Testing — Pact Standards

## Philosophy
Contract tests verify that service consumers and providers agree on API shape without
requiring both services to be running simultaneously. Use Pact for all async and sync
service-to-service communication.

## When to Write Contract Tests
- Every HTTP service-to-service call (consumer-driven)
- Every SQS message consumed from another service (message contracts)
- Frontend ↔ API Gateway (consumer = web/mobile, provider = api-gateway)

## Tooling
- **Pact JVM** for Java-to-Java service contracts
- **pact-js** for frontend (TypeScript) → API Gateway contracts
- **Pact Broker** for contract sharing (self-hosted or pactflow.io)
- Consumer tests generate pact files; provider tests verify them

---

## Java — Consumer-Side (HTTP)
```java
// user-service tests: consuming auth-service's /api/v1/users/me endpoint
@ExtendWith(PactConsumerTestExt.class)
@PactTestFor(providerName = "auth-service", hostInterface = "localhost")
class AuthServiceConsumerTest {

    @Pact(consumer = "user-service")
    public RequestResponsePact getUserByToken(PactDslWithProvider builder) {
        return builder
            .given("a valid JWT for user uuid-123 in tenant tenant-abc")
            .uponReceiving("request to get current user")
                .method("GET")
                .path("/api/v1/auth/me")
                .headers("Authorization", like("Bearer eyJ..."))
            .willRespondWith()
                .status(200)
                .body(newJsonBody(o -> {
                    o.uuid("userId");
                    o.uuid("tenantId");
                    o.stringMatcher("email", "[^@]+@[^.]+\\..+", "user@example.com");
                    o.array("roles", a -> a.stringValue("ROLE_USER"));
                }).build())
            .toPact();
    }

    @Test
    @PactTestFor(pactMethod = "getUserByToken")
    void should_deserializeUserFromAuthService(MockServer mockServer) {
        var client = new AuthServiceClient(mockServer.getUrl());
        var user = client.getCurrentUser("valid-token");

        assertThat(user.userId()).isNotNull();
        assertThat(user.tenantId()).isNotNull();
        assertThat(user.email()).contains("@");
    }
}
```

## Java — Provider-Side Verification
```java
@Provider("auth-service")
@PactBroker(
    url = "${PACT_BROKER_URL}",
    authentication = @PactBrokerAuth(token = "${PACT_BROKER_TOKEN}")
)
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
class AuthServiceProviderPactTest {

    @LocalServerPort
    private int port;

    @BeforeEach
    void setup(PactVerificationContext context) {
        context.setTarget(new HttpTestTarget("localhost", port));
    }

    @State("a valid JWT for user uuid-123 in tenant tenant-abc")
    void setupValidUser() {
        // Insert test data: user uuid-123 in tenant tenant-abc
        userRepository.save(TestDataBuilder.aUser()
            .withId("uuid-123")
            .withTenantId("tenant-abc")
            .build());
    }

    @TestTemplate
    @ExtendWith(PactVerificationInvocationContextProvider.class)
    void pactVerificationTestTemplate(PactVerificationContext context) {
        context.verifyInteraction();
    }
}
```

---

## TypeScript/Frontend — Consumer Contract (pact-js)
```typescript
// apps/web/src/features/users/api/usersApi.contract.test.ts
describe('Users API Contract', () => {
  const provider = new PactV3({
    consumer: 'web-app',
    provider: 'api-gateway',
    dir: path.resolve(process.cwd(), 'pacts'),
  });

  it('fetches paginated users for a tenant', () => {
    return provider
      .given('tenant-abc has 3 users')
      .uponReceiving('GET /api/v1/users with valid auth')
      .withRequest({
        method: 'GET',
        path: '/api/v1/users',
        headers: { Authorization: like('Bearer token') },
      })
      .willRespondWith({
        status: 200,
        headers: { 'Content-Type': 'application/json' },
        body: {
          users: eachLike({
            id: uuid(),
            email: email('user@example.com'),
            name: string('Test User'),
            tenantId: uuid(),
          }),
          pagination: {
            nextCursor: nullable(string()),
            hasMore: boolean(),
          },
        },
      })
      .executeTest(async (mockServer) => {
        const client = createApiClient({ baseUrl: mockServer.url });
        const result = await client.users.list({ tenantId: 'tenant-abc' });

        expect(result.users).toHaveLength(1); // eachLike generates 1 by default
        expect(result.users[0].email).toBeDefined();
      });
  });
});
```

---

## Message Contract (SQS Events)
```java
// notification-service consuming UserCreatedEvent from user-service
@ExtendWith(PactConsumerTestExt.class)
class UserCreatedEventConsumerTest {

    @Pact(consumer = "notification-service", provider = "user-service")
    public MessagePact userCreatedEventContract(MessagePactBuilder builder) {
        return builder
            .given("a user was created")
            .expectsToReceive("UserCreatedEvent")
            .withContent(newJsonBody(o -> {
                o.uuid("userId");
                o.uuid("tenantId");
                o.stringMatcher("email", "[^@]+@[^.]+\\..+");
                o.datetime("occurredAt", "yyyy-MM-dd'T'HH:mm:ss'Z'");
            }).build())
            .toPact();
    }

    @Test
    @PactTestFor(pactMethod = "userCreatedEventContract", providerType = ProviderType.ASYNCH)
    void should_processUserCreatedEvent(List<Message> messages) {
        var handler = new UserCreatedEventHandler(mockEmailService);
        handler.handle(objectMapper.readValue(messages.get(0).contentsAsString(), UserCreatedEvent.class));

        verify(mockEmailService).sendWelcomeEmail(any());
    }
}
```

## Pact Broker CI Workflow
- Consumer tests run on every PR → publish pact to Pact Broker
- Provider tests run on every PR → verify pacts from Pact Broker
- `can-i-deploy` check before any deployment:
  ```bash
  pact-broker can-i-deploy --pacticipant user-service --version $VERSION --to-environment staging
  ```
- Never deploy if `can-i-deploy` returns non-zero
