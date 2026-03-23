---
name: document
description: Generate or update documentation for code, APIs, or architecture
mode: ask
---

Generate documentation for the following target.

**Target:** ${input:targetDescription}

---

## Documentation Steps

### 1. Analyze the Target

- Read the code or system being documented
- Identify the audience (developer, operator, end-user)
- Determine the appropriate documentation type

### 2. Generate Documentation

#### For a Module/Package:

- What it does (one paragraph)
- How to use it (code examples)
- Public API surface (functions, classes, types)
- Configuration options
- Error handling behavior

#### For an API Endpoint:

- Method and path
- Request parameters and body schema
- Response schema with examples
- Error codes and situations
- Authentication requirements
- Rate limits

#### For Architecture:

- High-level overview
- C4 diagram (Mermaid)
- Key design decisions (link to ADRs)
- Data flow for sensitive operations

### 3. Review

- Verify all examples actually work
- Ensure completeness — no undocumented public API
- Check that explanations make sense to someone with zero context

## Output

Produce the documentation in markdown, ready to add to the repository.
Include:

- File path where the documentation should live
- The complete documentation content
- Any diagrams in Mermaid format
