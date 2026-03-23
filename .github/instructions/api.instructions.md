---
applyTo: "docs/api/**/*.{yaml,yml},services/*/src/main/**/*Controller.java,services/*/src/main/**/*Router.py"
---

# API Design Standards — OpenAPI First

## Design-First Workflow
1. Write the OpenAPI 3.1 spec in `/docs/api/{service-name}.yaml` FIRST
2. Get spec reviewed in PR before any implementation starts
3. Generate server stubs from spec (never hand-write boilerplate)
4. Validate response shapes match spec in integration tests

## OpenAPI Spec Structure
```yaml
openapi: 3.1.0
info:
  title: User Service API
  version: 1.0.0
  description: |
    Manages users within tenant boundaries.
    All endpoints require Bearer JWT authentication.
  contact:
    name: Platform Team
    email: platform@example.com

servers:
  - url: https://api.saas.example.com/api/v1
    description: Production
  - url: https://api-staging.saas.example.com/api/v1
    description: Staging

security:
  - BearerAuth: []   # Default: all endpoints require auth

paths:
  /users:
    get:
      summary: List users for the authenticated tenant
      operationId: listUsers
      tags: [Users]
      parameters:
        - $ref: '#/components/parameters/CursorParam'
        - $ref: '#/components/parameters/LimitParam'
      responses:
        '200':
          description: Paginated list of users
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/UserListResponse'
        '401': { $ref: '#/components/responses/Unauthorized' }
        '403': { $ref: '#/components/responses/Forbidden' }
```

## URL Conventions
```
GET    /api/v1/users              # List (paginated)
POST   /api/v1/users              # Create
GET    /api/v1/users/{userId}     # Get single
PUT    /api/v1/users/{userId}     # Full replace
PATCH  /api/v1/users/{userId}     # Partial update
DELETE /api/v1/users/{userId}     # Soft delete

# Nested resources (max 2 levels deep)
GET    /api/v1/users/{userId}/roles
POST   /api/v1/users/{userId}/roles
DELETE /api/v1/users/{userId}/roles/{roleId}

# Actions (non-CRUD) — use verb noun suffix
POST   /api/v1/users/{userId}/deactivate
POST   /api/v1/users/{userId}/resend-verification
POST   /api/v1/subscriptions/{id}/cancel
```

## HTTP Status Codes
| Status | When |
|---|---|
| 200 | Successful GET, PATCH, PUT |
| 201 | Successful POST (resource created) — include `Location` header |
| 204 | Successful DELETE, POST with no response body |
| 400 | Bad request — malformed JSON, invalid types |
| 401 | Unauthenticated — missing/invalid/expired token |
| 403 | Unauthorized — authenticated but lacks permission |
| 404 | Resource not found (or forbidden — reveal nothing) |
| 409 | Conflict — duplicate resource, stale update |
| 422 | Validation error — well-formed but semantically invalid |
| 429 | Rate limited — include `Retry-After` header |
| 500 | Internal server error — generic, no detail to client |

## Error Response Format (RFC 7807)
```json
{
  "type": "https://api.saas.example.com/errors/validation-error",
  "title": "Validation Error",
  "status": 422,
  "detail": "One or more fields failed validation",
  "instance": "/api/v1/users",
  "traceId": "01HT5XQ...",
  "errors": [
    { "field": "email", "message": "must be a valid email address" },
    { "field": "name", "message": "must not be blank" }
  ]
}
```

## Pagination — Cursor-Based
```json
// Request: GET /api/v1/users?limit=20&cursor=eyJ...
// Response:
{
  "data": [...],
  "pagination": {
    "nextCursor": "eyJpZCI6MTAwfQ==",  // base64 encoded cursor
    "hasMore": true,
    "count": 20
  }
}
```
- Max `limit`: 100 — reject anything higher with 400
- Cursor encodes: `{ lastId, lastCreatedAt }` — never page numbers
- Consistent ordering required: always `ORDER BY created_at DESC, id DESC`

## Request/Response Standards
- Always return `Content-Type: application/json`
- Request body: always `application/json`
- File uploads: `multipart/form-data` with size limits
- Dates: ISO 8601 UTC strings (`2024-03-23T14:30:00Z`) — never epoch timestamps
- IDs: UUIDs v7 (time-ordered) — never sequential integers in API

## Versioning
- URL path versioning: `/api/v1/`, `/api/v2/`
- Keep v1 working — breaking changes require v2
- Sunset header when deprecating: `Sunset: Sat, 31 Dec 2024 23:59:59 GMT`
- Never rename/remove fields within a version — add new fields only

## Security in API Design
- NEVER include sensitive data in responses unless explicitly required:
  - Password hashes, tokens, internal IDs, database credentials
  - Other tenants' data
- Rate limit response: include `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `Retry-After`
- Idempotency: POST endpoints should accept `Idempotency-Key` header to prevent duplicate operations
