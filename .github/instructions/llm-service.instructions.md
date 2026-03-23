---
applyTo: "services/llm-service/**/*.py"
---

# LLM Service (Python/FastAPI) — Coding Standards

## Stack
- Python 3.12 with strict type hints — no untyped public functions
- FastAPI 0.110+ for API layer
- LangChain 0.2+ / LangGraph for orchestration
- Pydantic v2 for all I/O models
- SQLAlchemy 2.x + asyncpg for async DB access
- Redis (via redis-py async) for caching and session state
- Ruff for linting + formatting (replaces flake8 + black + isort)
- pytest + pytest-asyncio for testing

## Project Structure
```
services/llm-service/
├── src/
│   ├── api/
│   │   ├── routes/         # FastAPI routers
│   │   ├── middleware/     # Auth, tenant context, rate limiting
│   │   └── deps.py         # FastAPI dependency injection
│   ├── core/
│   │   ├── config.py       # Settings (pydantic-settings)
│   │   ├── security.py     # JWT validation
│   │   └── logging.py      # Structured logging setup
│   ├── domain/
│   │   ├── models/         # Pure domain models (dataclasses/Pydantic)
│   │   └── ports/          # Abstract interfaces (hexagonal)
│   ├── agents/             # LangChain/LangGraph agent definitions
│   │   ├── base.py
│   │   └── {feature}_agent.py
│   ├── chains/             # Reusable LangChain chains
│   ├── tools/              # LangChain tools
│   ├── adapters/
│   │   ├── llm/            # LLM provider adapters (OpenAI, Anthropic)
│   │   ├── vector_store/   # pgvector, Pinecone adapters
│   │   └── db/             # SQLAlchemy repositories
│   └── main.py             # FastAPI app factory
├── tests/
│   ├── unit/
│   ├── integration/
│   └── conftest.py
├── pyproject.toml
└── Dockerfile
```

## FastAPI Standards

### App Factory Pattern
```python
# src/main.py
def create_app() -> FastAPI:
    app = FastAPI(
        title="LLM Service",
        version="1.0.0",
        docs_url="/api/docs" if settings.environment != "production" else None,
    )
    app.add_middleware(TenantContextMiddleware)
    app.add_middleware(RequestLoggingMiddleware)
    app.include_router(chat_router, prefix="/api/v1")
    return app
```

### Dependency Injection
```python
# deps.py — use FastAPI DI for all dependencies
async def get_current_user(
    token: Annotated[str, Depends(oauth2_scheme)],
    jwt_service: Annotated[JwtService, Depends()],
) -> AuthenticatedUser:
    return await jwt_service.validate_and_extract(token)

async def get_tenant_context(
    user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> TenantContext:
    return TenantContext(tenant_id=user.tenant_id, user_id=user.user_id)
```

## Pydantic v2 — All I/O
- Every request body, response model, and config MUST use Pydantic BaseModel
- Use `model_config = ConfigDict(frozen=True)` for immutable models
- Validate all input with field validators — never raw dict access from requests
- Mask sensitive fields in `model_post_init` or custom serializers

```python
class ChatRequest(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    message: Annotated[str, Field(min_length=1, max_length=4000)]
    conversation_id: UUID | None = None
    stream: bool = False

class ChatResponse(BaseModel):
    response: str
    conversation_id: UUID
    usage: TokenUsage
    model: str
```

## LangChain/LangGraph Standards

### Agent Pattern
```python
# agents/base.py
class BaseAgent(ABC):
    def __init__(self, llm: BaseChatModel, tools: list[BaseTool]) -> None:
        self._llm = llm
        self._tools = tools

    @abstractmethod
    async def invoke(self, input: AgentInput, config: RunnableConfig) -> AgentOutput:
        ...

# Always use async — LangChain supports async natively
class ChatAgent(BaseAgent):
    async def invoke(self, input: AgentInput, config: RunnableConfig) -> AgentOutput:
        graph = self._build_graph()
        result = await graph.ainvoke(input.to_dict(), config=config)
        return AgentOutput.from_dict(result)
```

### LLM Provider Abstraction
- Never hardcode OpenAI/Anthropic API calls — use LangChain abstraction
- Provider configured via environment: `LLM_PROVIDER=openai|anthropic`
- API keys via AWS Secrets Manager — never `.env` in production
- Implement fallback: primary provider → secondary on rate limit or error

### Prompt Management
- All prompts in `src/prompts/` as `.yaml` files — never hardcoded strings
- Version prompts: `prompt_v1.yaml`, `prompt_v2.yaml`
- Use LangChain `ChatPromptTemplate.from_template()` — parameterized, not f-strings

## Multi-tenancy in LLM Service
- Tenant context in all LangChain runs via `RunnableConfig.metadata`
- Vector store namespacing: separate collection/namespace per tenant
- Conversation history scoped to `tenant_id + user_id + conversation_id`
- LLM usage metered per tenant — emit usage events to SQS for billing-service

## Rate Limiting & Cost Control
- Per-tenant token budget enforced (hard limit via Redis counter)
- Request queuing for burst protection: SQS queue with ECS worker pool
- Model selection tiered by tenant plan: GPT-4o (premium) / GPT-4o-mini (base)
- Always log `prompt_tokens`, `completion_tokens`, `total_cost_usd` per request

## Streaming
- Use FastAPI `StreamingResponse` with Server-Sent Events for streaming completions
- Validate tenant rate limits BEFORE starting stream
- Handle partial responses gracefully — always save partial completion on disconnect

## Security
- JWT validation against auth-service JWKS endpoint (cache keys 24h)
- Input sanitization: strip prompt injection patterns from user messages
- Content filtering: validate LLM output before returning (moderation API or custom)
- Audit log all LLM invocations: tenant, user, model, tokens, latency
- Never include system prompts or internal context in API responses

## Logging
- Use `structlog` for structured JSON logging — never print()
- Include: `trace_id`, `tenant_id`, `user_id`, `model`, `latency_ms` in every LLM log
- Log prompt/completion excerpts only in debug mode — never in production

## Testing
```python
# Always mock LLM calls in unit tests — never call real APIs
@pytest.fixture
def mock_llm() -> MagicMock:
    mock = MagicMock(spec=BaseChatModel)
    mock.ainvoke.return_value = AIMessage(content="mocked response")
    return mock

# Integration tests use recorded cassettes (pytest-recording/VCR)
```
