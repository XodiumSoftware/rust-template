# Guide

## Purpose

This guide exists to help anyone get started with this template. Placeholders and template instructions are intentional; replace them with real project content when creating a project, without treating valid defaults as placeholders.

## Set up and rename a project

Install stable Rust with rustfmt and Clippy, plus [`just`](https://github.com/casey/just) for the task commands. The repository configures `sccache` as its compiler cache; install it or remove the `rustc-wrapper` line from `.cargo/config.toml`.

Review the template files and replace placeholders such as `<repo>`, `<Project Name>`, `<project_number>`, and other angle-bracketed markers with the actual project values. Not every file contains placeholders.

The default `package.name` in `Cargo.toml` is the valid Cargo package name `rust-template`; change it there when renaming the project. Both `src/main.rs` and `PROJECT_NAME` in `src/lib.rs` read `CARGO_PKG_NAME`, so a package rename requires no corresponding source edit. Replace the example startup and greeting logic separately with the project's real behavior.

Keep `Cargo.lock` tracked and let Cargo update it when dependencies change. CI uses `--locked` for Clippy, tests, and the release build, so an out-of-date lockfile fails those checks.

## Validate changes

Run the full local suite before submitting changes:

```bash
just validate
```

This runs Clippy with pedantic lints and warnings denied, `cargo fmt --all -- --check`, `cargo test`, and `cargo build --release`. Use `just test` for the unit tests alone and `just lint` for Clippy alone.

## Continuous integration

`.github/workflows/general.yml` runs for pushes and pull requests targeting `main` or `dev`, and through manual workflow dispatch. GitHub Actions is enabled for the template repository. Repository settings are not copied into generated projects, so check that Actions is enabled in each new repository.
