---
name: api-contract
description: Design an OpenAPI 3.1 spec for a new service endpoint or feature from requirements
mode: edit
---

Design and write an OpenAPI 3.1 specification for the following API requirement.

**API Requirement:** ${input:apiRequirement}
**Service:** ${input:serviceName}

Save the spec to `/docs/api/{service-name}.yaml` (or append to existing file if it exists).

## Design Rules to Follow:

### URL Design
- Plural nouns for resources: `/users`, `/subscriptions`
- Kebab-case for multi-word paths: `/user-profiles`
- Path params for single resource: `/users/{userId}`
- Max 2 levels of nesting: `/users/{userId}/roles`
- Actions as POST with verb: `/users/{userId}/deactivate`

### Response Status Codes
- 200: successful GET/PATCH/PUT
- 201: successful POST (creation) + `Location` header
- 204: successful DELETE | action with no body
- 400: malformed request
- 401: unauthenticated
- 403: unauthorized
- 404: not found
- 409: conflict/duplicate
- 422: validation error (with error details)
- 429: rate limited

### Pagination (for list endpoints)
```yaml
UserListResponse:
  type: object
  required: [data, pagination]
  properties:
    data:
      type: array
      items:
        $ref: '#/components/schemas/User'
    pagination:
      type: object
      required: [hasMore]
      properties:
        nextCursor:
          type: string
          nullable: true
        hasMore:
          type: boolean
        count:
          type: integer
```

### Error Response (RFC 7807)
```yaml
ProblemDetail:
  type: object
  required: [type, title, status]
  properties:
    type:
      type: string
      format: uri
    title:
      type: string
    status:
      type: integer
    detail:
      type: string
    instance:
      type: string
    traceId:
      type: string
    errors:
      type: array
      items:
        type: object
        properties:
          field: { type: string }
          message: { type: string }
```

### Security
- All endpoints default to BearerAuth unless explicitly public
- Include `x-tenant-scoped: true` extension on multi-tenant endpoints

### What Fields to Include in Schemas
- Always `id` (UUID v7 format)
- Always `tenantId` (UUID)
- Always `createdAt` and `updatedAt` (ISO 8601 datetime)
- Never include: password hashes, internal tokens, other tenants' data

## Full Spec Template:
```yaml
openapi: 3.1.0
info:
  title: {Service Name} API
  version: 1.0.0
  description: |
    {Description of what this service does}
    All endpoints require Bearer JWT authentication unless marked public.

servers:
  - url: https://api.saas.example.com/api/v1
    description: Production
  - url: https://api-staging.saas.example.com/api/v1
    description: Staging

security:
  - BearerAuth: []

tags:
  - name: {TagName}
    description: {Brief description}

paths:
  # Define paths here

components:
  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

  parameters:
    CursorParam:
      name: cursor
      in: query
      schema: { type: string }
    LimitParam:
      name: limit
      in: query
      schema: { type: integer, minimum: 1, maximum: 100, default: 20 }
    UserIdParam:
      name: userId
      in: path
      required: true
      schema: { type: string, format: uuid }

  responses:
    Unauthorized:
      description: Missing or invalid authentication token
      content:
        application/problem+json:
          schema: { $ref: '#/components/schemas/ProblemDetail' }
    Forbidden:
      description: Authenticated but lacks required permissions
      content:
        application/problem+json:
          schema: { $ref: '#/components/schemas/ProblemDetail' }
    NotFound:
      description: Resource not found
      content:
        application/problem+json:
          schema: { $ref: '#/components/schemas/ProblemDetail' }
    ValidationError:
      description: Input validation failed
      content:
        application/problem+json:
          schema: { $ref: '#/components/schemas/ProblemDetail' }

  schemas:
    # Define schemas here
    ProblemDetail:
      # (as above)
```

After writing the spec:
1. Note any design decisions that need clarification
2. List any Jira tickets that should be created per endpoint
3. Flag any endpoints that need rate limiting
