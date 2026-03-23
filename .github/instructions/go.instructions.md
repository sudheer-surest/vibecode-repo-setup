---
applyTo: "**/*.go"
---

# Go Coding Standards

## Style & Formatting

- `gofmt` / `goimports` on every save — non-negotiable
- Follow [Effective Go](https://go.dev/doc/effective_go) and Go Code Review Comments
- Use `golangci-lint` with a project `.golangci.yml` config
- Max function length: 50 lines

## Naming

- Exported names: `PascalCase`; unexported: `camelCase`
- Interfaces: verb-based names (`Reader`, `Writer`, `Stringer`), not `IReader`
- Packages: short, lowercase, single-word (no `_` or `mixedCaps`)
- Avoid stutter: `http.Client`, not `http.HTTPClient`

## Error Handling

- Always handle errors explicitly — never use blank identifier `_` for error returns without justification
- Use `fmt.Errorf("context: %w", err)` to wrap errors with context
- Use sentinel errors or custom error types for expected error conditions
- Check errors immediately after the call that produces them
- Use `errors.Is()` and `errors.As()` for error inspection

```go
// ✅ Explicit error handling with wrapping
user, err := repo.FindByID(ctx, id)
if err != nil {
    return fmt.Errorf("finding user %s: %w", id, err)
}

// ❌ Ignoring errors
user, _ := repo.FindByID(ctx, id)
```

## Concurrency

- Use goroutines and channels for concurrent work
- Always use `context.Context` for cancellation and timeouts
- Use `sync.WaitGroup` or `errgroup.Group` for goroutine lifecycle management
- Never leak goroutines — ensure every goroutine has a clear exit path
- Use `sync.Mutex` for shared state; prefer channels for coordination

## Design Patterns

- Accept interfaces, return structs
- Keep interfaces small (1–3 methods) — the bigger the interface, the weaker the abstraction
- Use functional options pattern for configurable constructors
- Use `context.Context` as the first parameter of functions that do I/O
- Struct embedding for composition — not inheritance simulation

## Project Structure

- Follow [Standard Go Project Layout](https://github.com/golang-standards/project-layout) as guidance
- `cmd/` for entry points, `internal/` for private packages, `pkg/` for public libraries
- One package per directory

## Testing

- Use standard `testing` package — external frameworks optional (`testify` is common)
- Table-driven tests for multiple cases
- Test file naming: `*_test.go` in the same package
- Use `testify/assert` or `testify/require` for readability (optional)
- Use `httptest` for HTTP handler testing
- Use `go test -race` to detect race conditions

```go
func TestCreateUser(t *testing.T) {
    tests := []struct {
        name    string
        input   UserCreate
        wantErr bool
    }{
        {"valid input", UserCreate{Email: "a@b.com"}, false},
        {"empty email", UserCreate{Email: ""}, true},
    }
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            _, err := svc.Create(context.Background(), tt.input)
            if (err != nil) != tt.wantErr {
                t.Errorf("Create() error = %v, wantErr %v", err, tt.wantErr)
            }
        })
    }
}
```

## Anti-Patterns to Avoid

- `panic()` for expected errors — only for truly unrecoverable programmer errors
- Global mutable state (`init()` for side effects)
- Ignoring `context.Context` cancellation
- Premature abstraction via large interfaces
- `interface{}` / `any` without type assertions or generics
