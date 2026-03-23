---
applyTo: "**/*.py"
---

# Python Coding Standards

## Style & Formatting

- Follow PEP 8; enforce with `ruff` or `black` + `isort`
- Max line length: 88 (black default) or 120 (configurable)
- Use `ruff` for linting — replaces flake8, isort, pyupgrade, and more

## Type Hints

- Type hints required on all public functions and methods
- Use `from __future__ import annotations` for modern syntax in older Python
- Use `typing` generics: `list[str]`, `dict[str, int]`, `T | None` (Python 3.10+)
- Run `mypy --strict` or `pyright` for type checking

## Data Modeling

- Use `dataclasses` or `Pydantic` for structured data — no raw dicts for domain objects
- Use `Pydantic` for I/O boundaries (API request/response, config, external data)
- Use `Enum` for fixed sets of values

## Error Handling

- Use specific exception types — never bare `except:` or `except Exception:`
- Create custom exception classes for domain errors
- Use `contextlib.suppress()` only for expected, documented cases
- Log exceptions with `logger.exception()` to preserve tracebacks

## Functions & Design

- Max function length: 50 lines
- Single responsibility — one function, one job
- Prefer pure functions where possible (no side effects)
- Use `*args` and `**kwargs` sparingly — explicit parameters are clearer

## Project Structure

- Use `src/` layout for packages
- Virtual environments required — `venv`, `poetry`, or `uv`
- Pin dependencies in `requirements.txt` or `pyproject.toml`
- Use `pyproject.toml` as the single config file when possible

## Testing

- Framework: `pytest` (not `unittest`)
- Fixtures over setup/teardown methods
- Use `pytest-cov` for coverage, `pytest-mock` for mocking
- Test file naming: `test_<module>.py` or `<module>_test.py`
- Use `factory_boy` or fixtures for test data — no hardcoded test objects

## Patterns

```python
# ✅ Good: Type hints, dataclass, explicit error handling
from dataclasses import dataclass

@dataclass(frozen=True)
class UserCreate:
    email: str
    name: str

def create_user(command: UserCreate) -> User:
    if not command.email:
        raise ValueError("Email is required")
    return user_repo.save(User(email=command.email, name=command.name))

# ❌ Bad: No types, raw dict, bare except
def create_user(data):
    try:
        return db.save(data)
    except:
        pass
```

## Anti-Patterns to Avoid

- Mutable default arguments: `def f(items=[])` → use `def f(items: list | None = None)`
- Global mutable state
- `import *` — always explicit imports
- String concatenation for SQL or shell commands
- `os.system()` or `shell=True` in subprocess calls
