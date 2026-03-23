---
applyTo: "**/*.rs"
---

# Rust Coding Standards

## Style & Formatting

- `rustfmt` on every save — non-negotiable
- `clippy` with `#![warn(clippy::all, clippy::pedantic)]` — fix all warnings
- Follow the Rust API Guidelines: https://rust-lang.github.io/api-guidelines/
- Max function length: 50 lines

## Error Handling

- Use `Result<T, E>` for fallible operations — never `panic!()` for expected errors
- Use `Option<T>` for values that may be absent
- Avoid `.unwrap()` and `.expect()` outside tests — use `?` operator or match
- Create domain-specific error enums with `thiserror`
- Use `anyhow` for application-level error propagation (not libraries)

```rust
// ✅ Proper error handling
use thiserror::Error;

#[derive(Error, Debug)]
pub enum UserError {
    #[error("user not found: {0}")]
    NotFound(String),
    #[error("invalid email format")]
    InvalidEmail,
}

fn find_user(id: &str) -> Result<User, UserError> {
    repo.find(id).ok_or_else(|| UserError::NotFound(id.to_string()))
}

// ❌ Don't use unwrap in production code
let user = repo.find(id).unwrap();
```

## Ownership & Borrowing

- Prefer borrowing (`&T`, `&mut T`) over cloning
- Use `Clone` only when ownership transfer is actually needed
- Prefer `&str` over `String` in function parameters
- Use `Cow<'_, str>` when a function may or may not need to allocate
- Document lifetime parameters when non-obvious

## Data Types

- Use `struct` with named fields for domain objects — not tuples for complex data
- Use `enum` with variants for state machines and domain variants
- Derive `Debug`, `Clone`, `PartialEq` on public types as appropriate
- Use newtypes for type safety: `struct UserId(String)`

## Concurrency

- Use `tokio` or `async-std` for async runtime
- Prefer `Arc<Mutex<T>>` or channels over shared mutable state
- Use `Send + Sync` bounds explicitly when needed
- Avoid holding locks across `.await` points

## Project Structure

- `lib.rs` for library crate, `main.rs` for binary
- Modules map to files/directories
- Keep `pub` surface area small — expose only what's needed
- Use `mod.rs` or filename-based modules (prefer filename-based in 2021+ edition)

## Testing

- Tests in `#[cfg(test)] mod tests` within the same file for unit tests
- Integration tests in `tests/` directory
- Use `#[test]`, `#[tokio::test]` for async
- Use `assert_eq!`, `assert_ne!`, `assert!(matches!(...))` for assertions
- Property-based testing with `proptest` for complex logic

## Dependencies

- Pin versions in `Cargo.toml`
- Run `cargo audit` regularly for known vulnerabilities
- Minimize dependency count — check if stdlib covers the need first
- Review transitive dependencies for security-sensitive crates

## Anti-Patterns to Avoid

- `.unwrap()` / `.expect()` in production paths
- `unsafe` without a `// SAFETY:` comment justifying correctness
- Large `match` arms — extract to functions
- `String` where `&str` suffices
- Ignoring compiler warnings
