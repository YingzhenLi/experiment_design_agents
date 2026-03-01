# Code Conventions

Standards for code style, commit conventions, documentation, and testing across the Coding team. All coding specialists must follow these conventions. Code lead may update as needed.

**Last Updated:** [YYYY-MM-DD]
**Managed by:** code_lead

---

## Language Standards

### Python (default)
- **Version:** Python 3.10+
- **Style:** PEP 8 (enforced via `black` formatter, `ruff` linter)
- **Type hints:** Required for all public function signatures
- **Docstrings:** Google style for all public functions and classes
- **Imports:** Sorted with `isort`; absolute imports preferred over relative

### Other Languages
- Define standards per-language when introduced. Follow the dominant community style guide (e.g., rustfmt for Rust, gofmt for Go).

## Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Functions | `snake_case` | `compute_gradient()` |
| Classes | `PascalCase` | `DataPipeline` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_EPOCHS` |
| Private | `_leading_underscore` | `_internal_state` |
| Modules | `snake_case` | `data_loader.py` |
| Test files | `test_<module>.py` | `test_data_loader.py` |

## Project Structure

```
project/
├── src/                   # Source code
│   ├── __init__.py
│   ├── models/            # Model definitions
│   ├── data/              # Data loading and processing
│   ├── training/          # Training loops
│   ├── evaluation/        # Evaluation and metrics
│   └── utils/             # Shared utilities
├── tests/                 # Test suite
│   ├── unit/
│   ├── integration/
│   └── e2e/
├── configs/               # Configuration files
├── scripts/               # One-off scripts
├── notebooks/             # Jupyter notebooks (exploratory only)
└── docs/                  # Documentation
```

## Commit Conventions

### Format
```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types
| Type | Use |
|------|-----|
| `feat` | New feature |
| `fix` | Bug fix |
| `refactor` | Code restructuring (no behaviour change) |
| `test` | Adding or modifying tests |
| `docs` | Documentation changes |
| `perf` | Performance improvement |
| `ci` | CI/CD changes |
| `chore` | Maintenance (dependencies, configs) |

### Rules
- Subject line: imperative mood, lowercase, no period, max 72 characters
- Body: explain *why*, not *what* (the diff shows what)
- Reference task numbers from `code_tasks_action.md` when applicable

## Documentation

- **Code comments:** Explain *why*, not *what*. Only for non-obvious logic.
- **Docstrings:** Required for all public APIs. Include parameters, return types, and at least one example for complex functions.
- **README:** Every significant module should have a brief README explaining purpose, usage, and dependencies.

## Testing

- **Framework:** `pytest`
- **Naming:** `test_<function>_<scenario>_<expected>()`
- **Coverage tool:** `pytest-cov`
- **Minimum coverage:** No hard minimum; focus on critical path coverage
- **Test data:** Use fixtures, not hardcoded values. Pin random seeds for reproducibility.
- **CI integration:** All tests must pass before merge

## Dependency Management

- **Tool:** `pip` + `requirements.txt` or `pyproject.toml`
- **Pinning:** Exact versions for direct dependencies. Lock file for full dependency tree.
- **Updates:** Managed by mlops_engineer; reviewed before applying.

## Error Handling

- **Boundary validation:** All public APIs validate inputs and return clear error messages
- **Internal code:** Use assertions for invariants; raise specific exceptions for recoverable errors
- **Logging:** Use `logging` module with appropriate levels (DEBUG/INFO/WARNING/ERROR/CRITICAL)

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial conventions established with Python defaults |
