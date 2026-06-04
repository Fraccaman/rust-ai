# List available recipes
default:
    @just --list

# Compile the project
build:
    cargo build --locked

# Run the binary
run *ARGS:
    cargo run --locked -- {{ARGS}}

# Run tests with nextest
test:
    cargo nextest run --workspace --locked

# Format check + clippy (mirrors CI)
lint:
    cargo fmt --all --check
    taplo fmt --check
    cargo clippy --all-targets --all-features --locked -- -D warnings

# Auto-format the codebase
fmt:
    cargo fmt --all
    taplo fmt

# Install git pre-commit hook (runs fmt check + clippy)
hooks:
    git config core.hooksPath .githooks
    @echo "pre-commit hook installed (core.hooksPath -> .githooks)"

# Audit dependencies for security advisories
audit:
    cargo audit

# Run all checks before pushing
ci: lint test audit
