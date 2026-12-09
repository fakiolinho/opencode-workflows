#!/usr/bin/env bash
# Laravel + Rust gate. Adjust the crate path and test commands.
set -euo pipefail

if [[ "${OPENCODE_GATE_MODE:-final}" == "pre-commit" ]]; then
  files=$(git diff --cached --name-only --diff-filter=ACM)
else
  files=$(git diff --name-only origin/main...HEAD --diff-filter=ACM || true)
fi

php_files=$(printf '%s\n' "$files" | grep -E '\.php$' || true)
test_files=$(printf '%s\n' "$files" | grep -E '^tests/.*Test\.php$' || true)

if [[ -n "$php_files" ]]; then
  while IFS= read -r file; do php -l "$file" >/dev/null; done <<< "$php_files"
  # shellcheck disable=SC2086
  vendor/bin/phpstan analyse --no-progress --memory-limit=2G $php_files
fi

if [[ -n "$test_files" ]]; then
  # shellcheck disable=SC2086
  vendor/bin/phpunit $test_files
fi

cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
