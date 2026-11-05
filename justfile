# Rust task runner that works on Windows and Unix
# Install `just` once: https://github.com/casey/just

set unstable
set lists

# Windows gets a real shell so recipes can be written per-OS.
# Unix systems keep just's default `sh -cu` invocation.
[windows]
set shell := ["powershell.exe", "-NoProfile", "-Command"]

_default:
    @just --list

# ── Cross-platform helpers (pure `just` functions) ──

_exe := if os() == "windows" { ".exe" } else { "" }
# Forward slashes so the paths also work when interpolated into scripts.
_root := replace(justfile_directory(), "\\", "/")

# Crate name, read from Cargo.toml so the recipes stay correct after the
# project is renamed from the template placeholder.
_name := trim(replace_regex(join_list(read(_root + "/Cargo.toml"), "\n"), "(?s)^.*?\\[package\\][^\\n]*\\n[^\\n]*?name[[:space:]]*=[[:space:]]*\"([^\"]+)\".*$", "$1"))
_bin := _name + _exe
_dist := _root + "/dist"

# Lint with pedantic lints enabled and warnings treated as errors
lint:
    cargo clippy --all-targets --all-features -- -W clippy::pedantic -D warnings

# Check formatting
fmt-check:
    cargo fmt --all -- --check

# Format the project
fmt:
    cargo fmt --all

# Run tests
test:
    cargo test

# Build the project in release mode
build:
    cargo build --release

# Clean build artifacts
clean:
    cargo clean

# Generate Rust documentation
doc:
    cargo doc --no-deps
    @echo "Docs written to {{ _root }}/target/doc/{{ _name }}/index.html"

# Run the binary with trailing arguments (debug profile)
run *ARGS:
    cargo run -- {{ ARGS }}

# Run the binary with trailing arguments (release profile)
run-release *ARGS:
    cargo run --release -- {{ ARGS }}

# Build the release binary and copy it into dist/
[unix]
build-copy: build
    mkdir -p "{{ _dist }}"
    cp "{{ _root }}/target/release/{{ _bin }}" "{{ _dist }}/{{ _bin }}"
    @echo "Copied target/release/{{ _bin }} -> dist/{{ _bin }}"

[windows]
build-copy: build
    New-Item -ItemType Directory -Force -Path "{{ _dist }}" | Out-Null
    Copy-Item "{{ _root }}/target/release/{{ _bin }}" "{{ _dist }}/{{ _bin }}" -Force
    Write-Output "Copied target/release/{{ _bin }} -> dist/{{ _bin }}"

# Run the full validation suite used in CI
validate: lint fmt-check test build
