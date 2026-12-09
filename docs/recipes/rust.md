# Rust

Copy [`examples/rust/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/rust/opencode-review.yml) to
`.github/workflows/opencode-review.yml`.

The caller installs the Rust toolchain and mdBook, then calls the fix action with:

```yaml
gate-script: scripts/opencode-gate.sh
setup-command: cargo fetch --locked
```

`scripts/opencode-gate.sh`:

```sh
cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
mdbook build docs
```

Policy ideas:

- no speculative abstractions
- tests for behaviour changes
- catalog/data changes need a test or a signed-manifest check
