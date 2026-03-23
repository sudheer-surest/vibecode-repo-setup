# C4 System Context Diagram

```mermaid
C4Context
  title System Context — SaaS Platform

  Person(webUser, "Web User", "Authenticated tenant user accessing the web app")
  Person(mobileUser, "Mobile User", "Authenticated tenant user on iOS/Android")
  Person(adminUser, "Platform Admin", "Internal admin managing tenants")

  System(saasPlatform, "SaaS Platform", "Multi-tenant SaaS application with AI capabilities")

  System_Ext(cognito, "AWS Cognito", "Identity Provider — user pools, OAuth2/OIDC")
  System_Ext(stripe, "Stripe", "Payment processing and subscription management")
  System_Ext(openai, "OpenAI / Anthropic", "LLM API for AI features")
  System_Ext(ses, "AWS SES", "Transactional email delivery")
  System_Ext(pagerduty, "PagerDuty", "On-call alerting and incident management")

  Rel(webUser, saasPlatform, "Uses", "HTTPS/REST")
  Rel(mobileUser, saasPlatform, "Uses", "HTTPS/REST")
  Rel(adminUser, saasPlatform, "Administers", "HTTPS")

  Rel(saasPlatform, cognito, "Authenticates via", "OIDC/OAuth2")
  Rel(saasPlatform, stripe, "Processes payments", "HTTPS/Stripe SDK")
  Rel(saasPlatform, openai, "LLM completions", "HTTPS/OpenAI API")
  Rel(saasPlatform, ses, "Sends emails", "AWS SDK")
  Rel(saasPlatform, pagerduty, "Alerts on incidents", "HTTPS")
```

# C4 Container Diagram

```mermaid
C4Container
  title Container Diagram — SaaS Platform

  Person(user, "User", "Web or mobile user")

  Container(web, "Web App", "Next.js 14", "React SPA with Server Components")
  Container(mobile, "Mobile App", "React Native/Expo", "iOS and Android app")
  Container(admin, "Admin Dashboard", "Next.js 14", "Internal admin interface")

  Container(apiGateway, "API Gateway", "Spring Boot 3.3", "Route, auth, rate limiting")
  Container(authService, "Auth Service", "Spring Boot 3.3", "Identity, JWT issuance")
  Container(userService, "User Service", "Spring Boot 3.3", "User management, tenants")
  Container(billingService, "Billing Service", "Spring Boot 3.3", "Subscriptions, invoices")
  Container(notificationService, "Notification Service", "Spring Boot 3.3", "Email, push, in-app")
  Container(llmService, "LLM Service", "FastAPI/Python", "AI features, LangChain")

  ContainerDb(postgres, "PostgreSQL", "RDS Aurora 16", "Tenant data, isolated by tenant_id")
  ContainerDb(redis, "Redis", "ElastiCache 7", "Sessions, caching, rate limits")

  System_Ext(cognito, "AWS Cognito", "IdP")
  System_Ext(sqs, "AWS SQS/SNS", "Async messaging")

  Rel(user, web, "Uses", "HTTPS")
  Rel(user, mobile, "Uses", "HTTPS")
  Rel(web, apiGateway, "API calls", "HTTPS/REST")
  Rel(mobile, apiGateway, "API calls", "HTTPS/REST")
  Rel(admin, apiGateway, "Admin API", "HTTPS/REST")

  Rel(apiGateway, authService, "Validate tokens", "HTTP/internal")
  Rel(apiGateway, userService, "Routes to", "HTTP/internal")
  Rel(apiGateway, billingService, "Routes to", "HTTP/internal")
  Rel(apiGateway, llmService, "Routes to", "HTTP/internal")

  Rel(authService, cognito, "OAuth2/OIDC", "HTTPS")
  Rel(authService, redis, "Session store", "Redis protocol")
  Rel(userService, postgres, "Reads/writes", "JDBC")
  Rel(billingService, postgres, "Reads/writes", "JDBC")
  Rel(notificationService, sqs, "Consumes events", "AWS SDK")
  Rel(userService, sqs, "Publishes events", "AWS SDK")
  Rel(llmService, postgres, "Vector store", "asyncpg")
```
