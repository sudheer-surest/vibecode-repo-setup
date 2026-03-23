# Copilot Scaffold

A **stack-agnostic scaffold** for GitHub Copilot-assisted development. Provides coding standards, specialized agents, and reusable prompts that work with any tech stack.

Clone → customize to your stack → delete what you don't need.

## Quick Start

1. **Clone** this repo into your project (or copy `.github/` into an existing repo)
2. **Keep** the language instructions that match your stack, delete the rest
3. **Customize** `.github/copilot-instructions.md` with project-specific context
4. **Use agents** via `@agent-name` in Copilot Chat
5. **Use prompts** via the prompt picker in Copilot Chat

## Repository Structure

```
.github/
├── copilot-instructions.md       # Repo-wide Copilot context (auto-injected)
├── instructions/                  # Auto-applied coding standards by file type
│   ├── python.instructions.md     # Python (*.py)
│   ├── typescript.instructions.md # TypeScript/JavaScript (*.ts, *.tsx, *.js, *.jsx)
│   ├── java.instructions.md       # Java/Kotlin (*.java, *.kt)
│   ├── go.instructions.md         # Go (*.go)
│   ├── rust.instructions.md       # Rust (*.rs)
│   ├── swift.instructions.md      # Swift (*.swift)
│   ├── testing.instructions.md    # Universal testing standards
│   ├── security.instructions.md   # OWASP security enforcement
│   ├── commit-pr.instructions.md  # Git & PR standards
│   └── documentation.instructions.md
├── agents/                        # Specialized AI agents
│   ├── planner.agent.md           # Feature decomposition
│   ├── architect.agent.md         # System design & ADRs
│   ├── tdd.agent.md               # Test-Driven Development
│   ├── researcher.agent.md        # Codebase exploration
│   ├── reviewer.agent.md          # Code review
│   ├── security.agent.md          # Security scanning
│   ├── refactor.agent.md          # Code cleanup
│   └── docs.agent.md              # Documentation
└── prompts/                       # Reusable prompt templates
    ├── plan.prompt.md             # Feature planning
    ├── implement.prompt.md        # Implementation workflow
    ├── test.prompt.md             # Test generation
    ├── review.prompt.md           # Code review
    ├── debug.prompt.md            # Debugging
    ├── refactor.prompt.md         # Refactoring
    ├── research.prompt.md         # Technical research
    ├── optimize.prompt.md         # Performance
    ├── document.prompt.md         # Documentation
    ├── threat-model.prompt.md     # STRIDE threat modeling
    └── adr.prompt.md              # Architecture Decision Records
docs/
├── adr/                           # Architecture Decision Records
└── diagrams/                      # Mermaid diagrams
```

## How It Works

### Instructions (auto-applied)
Files in `.github/instructions/` use `applyTo` frontmatter to activate automatically when Copilot works on matching files. No manual invocation needed.

### Agents
Invoke via `@agent-name` in Copilot Chat:
| Agent | Purpose |
|-------|---------|
| `@planner` | Decompose features into epics, stories, tasks |
| `@architect` | System design, C4 diagrams, ADRs |
| `@tdd` | Test-Driven Development (Red → Green → Refactor) |
| `@researcher` | Research-first codebase exploration |
| `@reviewer` | Code review with severity ratings |
| `@security` | OWASP vulnerability scanning and fixing |
| `@refactor` | Dead code removal, complexity reduction |
| `@docs` | Documentation generation |

### Prompts
Select from the prompt picker in Copilot Chat:
| Prompt | Use Case |
|--------|----------|
| `plan` | Feature planning & decomposition |
| `implement` | Guided implementation |
| `test` | Test generation (unit, integration, e2e) |
| `review` | Structured code review |
| `debug` | Systematic debugging |
| `refactor` | Code improvement |
| `research` | Technical exploration |
| `optimize` | Performance optimization |
| `document` | Documentation generation |
| `threat-model` | STRIDE threat modeling |
| `adr` | Architecture Decision Records |

## Customization

### Adding a new language
1. Create `.github/instructions/<language>.instructions.md`
2. Add `applyTo` frontmatter with glob patterns for that language's file extensions
3. Add language-specific standards, patterns, and anti-patterns

### Adding a new agent
1. Create `.github/agents/<name>.agent.md`
2. Define `name`, `description`, and `tools` in frontmatter
3. Write the system prompt with responsibilities, workflows, and output formats

### Adding a new prompt
1. Create `.github/prompts/<name>.prompt.md`
2. Optionally add frontmatter with `description` and `mode`
3. Write the prompt template with variables using `${input:variableName}`

## License

MIT