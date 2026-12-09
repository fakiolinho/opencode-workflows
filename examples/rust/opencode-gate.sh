#!/usr/bin/env bash
# Rust repo gate. Adapt the commands to the repository.
set -euo pipefail

cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
mdbook build docs
