# Architecture Decision Records

This directory contains Architecture Decision Records (ADRs) for this project.

ADRs document significant technical decisions — why they were made, what alternatives were considered, and what the consequences are.

## Creating a New ADR

Use the `adr` prompt in Copilot Chat, or create manually:

1. Copy the template below
2. Name the file `NNNN-kebab-case-title.md` (sequential numbering)
3. Fill in all sections

## Template

See `.github/prompts/adr.prompt.md` for the full MADR template.

## Index

| ADR | Title | Status | Date |
|-----|-------|--------|------|
| — | No ADRs yet | — | — |
| [ADR-0001](0001-use-hexagonal-architecture.md) | Use Hexagonal Architecture for Backend Services | Accepted | 2024-03-23 |
| [ADR-0002](0002-multi-tenant-row-level-security.md) | Multi-tenancy via Row-Level Security with tenant_id | Accepted | 2024-03-23 |
| [ADR-0003](0003-event-driven-with-sqs-sns.md) | Event-driven Communication via AWS SQS and SNS | Accepted | 2024-03-23 |
| [ADR-0004](0004-cognito-as-identity-provider.md) | AWS Cognito as Identity Provider | Accepted | 2024-03-23 |
| [ADR-0005](0005-pact-for-contract-testing.md) | Pact for Consumer-Driven Contract Testing | Accepted | 2024-03-23 |
| [ADR-0006](0006-langchain-for-llm-abstraction.md) | LangChain as LLM Abstraction Layer | Accepted | 2024-03-23 |

## Creating a New ADR

Use the Copilot prompt: `@architect Create an ADR for: [decision topic]`

This will generate a new ADR following the MADR format in this directory.

Or use the prompt file: `.github/prompts/adr.prompt.md`

## ADR Format

We use the [MADR (Markdown Architectural Decision Records)](https://adr.github.io/madr/) format.

## Guidelines

- Every significant technical decision should have an ADR
- "Significant" = affects multiple services, introduces new patterns, or has security/performance implications
- ADRs are immutable records — supersede with a new ADR rather than editing old ones
- Status should always be: Proposed → Accepted (or Rejected) → Deprecated/Superseded
