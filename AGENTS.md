# <Project Name> — Claude Code Context

## Project at a Glance

- **Name:** <project_name>
- **Type:** Rust project
- **Language:** Rust (Edition 2024)

> This file & project was generated from a template. Replace all placeholders and update every section to match the actual project.

## Quick Commands

```bash
# Run the full local validation suite
just validate

# Run tests
cargo test

# Build for release
cargo build --release

# Generate Rust documentation
cargo doc --no-deps

# Clean build artifacts
cargo clean

# Lint with pedantic lints enabled; every warning is treated as an error.
cargo clippy --all-targets --all-features -- -W clippy::pedantic -D warnings
```

Builds go through `sccache`, set as `rustc-wrapper` in `.cargo/config.toml`. It
caches `cargo build`, `cargo clippy` and `cargo test` across `cargo clean` and
new worktrees; `sccache --show-stats` reports the hit rate and
`sccache --stop-server` releases the daemon. The wrapper needs the server
running, so a build that warns it cannot connect wants `sccache --start-server`.
Remove the `rustc-wrapper` line if `sccache` is not installed.

## Architecture Overview

### Entry Points

| File      | Purpose                        |
|-----------|--------------------------------|
| `main.rs` | Application entry point        |
| `lib.rs`  | Crate root; declare modules here |

### Project Structure

```
src/
├── main.rs           # Application entry point
├── lib.rs            # Crate root, module declarations
└── ...               # Add modules as the project grows
```

### Key Conventions

- **Register project modules and re-exports in `src/lib.rs` explicitly.** Do not use `mod.rs` files, and do not nest project module declarations inside other module files. Every project module must be declared directly in the crate root (`src/lib.rs`). Use `#[path = "..."]` attributes when a module file lives in a subdirectory.
- Clippy runs with pedantic lints enabled and warnings treated as errors through `-W clippy::pedantic -D warnings`.
- `unsafe_code = "deny"` forbids unsafe code; change that lint deliberately if a project needs an exception.
- Add `rustdoc` comments when you introduce public APIs, change interfaces, or add complex logic.

## Testing

- Run tests with `cargo test` or `just test`.
- Add unit tests in the same file under `#[cfg(test)] mod tests` when they help isolate logic or prevent regressions.

## Claude Code Workflow

### After Making Edits

**Always update documentation when code changes:**

1. **rustdoc comments** — Add/update if you:
    - Add new public APIs
    - Change component interfaces
    - Add complex logic
2. **Verification** — Run `just validate` to check linting, formatting, tests, and a release build.

**Rule of thumb:** If a code change would confuse someone reading the docs, update the docs.

## CI/CD

GitHub Actions workflows in `.github/workflows/`:

- **general.yml** — Lints, tests, and builds on pushes and pull requests targeting `main` or `dev`, plus manual workflow dispatches. Clippy, tests, and the release build use `--locked` with the tracked `Cargo.lock`.

## Memory System

Claude Code memory under `.claude/` is local and gitignored, so it is not tracked or shared across PCs. Review `.claude/memory/MEMORY.md` for existing local context when it exists.
