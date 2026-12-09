# Laravel + Rust

Copy [`examples/laravel-rust/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/laravel-rust/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

This is for a Laravel/PHP app with a Rust service or extension in the same
repository. The fix job installs PHP 8.3 and Rust, then runs:

```yaml
setup-command: |
  composer install -q --no-ansi --no-interaction --no-scripts --no-progress --prefer-dist
  cargo fetch --locked
```

`scripts/opencode-gate.sh` runs both sides:

```sh
php -l <changed files>
vendor/bin/phpstan analyse --no-progress --memory-limit=2G <changed files>
vendor/bin/phpunit <changed tests>

cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
```

Adjust the crate path if the Rust workspace is not at the repository root.

Policy ideas:

- keep the PHP and Rust boundaries explicit
- tests for behaviour changes on both sides
- no workflow edits
