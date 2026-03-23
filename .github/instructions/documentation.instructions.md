---
applyTo: "**/*.md,**/docs/**/*"
---

# Documentation Standards

## General Principles

- Documentation lives next to the code it describes
- Write for the reader who has zero context about this project
- Keep docs up to date — outdated docs are worse than no docs
- Use plain language — avoid jargon without explanation

## README Structure

Every project/package should have a README with at minimum:

1. **What it is** — one-paragraph description
2. **Quick start** — how to get running in <5 minutes
3. **Prerequisites** — what you need installed
4. **Usage** — key examples
5. **Development** — how to build, test, lint

## Code Comments

- Explain _why_, not _what_ (the code shows what)
- Comment on non-obvious decisions, workarounds, and constraints
- Use `TODO:`, `FIXME:`, `HACK:` prefixes with ticket reference when applicable
- Don't comment out code — delete it (version control remembers)

## API Documentation

- Every public API endpoint documented with: method, path, parameters, request/response examples, error codes
- Use OpenAPI 3.x for REST APIs
- Use GraphQL schema + descriptions for GraphQL APIs
- Include authentication requirements per endpoint

## Architecture Decision Records (ADRs)

- Record every significant technical decision in `docs/adr/`
- Use MADR format: Status, Context, Decision Drivers, Considered Options, Decision, Consequences
- ADRs are immutable once accepted — create a new ADR to supersede

## Diagrams

- Use Mermaid for diagrams (renders in GitHub, VS Code, most markdown viewers)
- Store in `docs/diagrams/`
- C4 model for architecture: Context → Container → Component → Code
- Sequence diagrams for complex flows
- Keep diagrams simple — one concept per diagram

## Changelog

- Follow [Keep a Changelog](https://keepachangelog.com/) format
- Categories: Added, Changed, Deprecated, Removed, Fixed, Security
- Update on every user-facing change
- Link to relevant PR/issue when possible

## Markdown Style

- One sentence per line (better diffs)
- Use ATX headers (`#`, `##`, `###`) — not underline style
- Code blocks with language identifier for syntax highlighting
- Use tables for structured comparisons
- Use admonitions sparingly (> **Note:** or > **Warning:**)
