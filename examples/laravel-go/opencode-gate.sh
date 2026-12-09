#!/usr/bin/env bash
# Laravel + Go gate. Adjust the module path and test commands.
set -euo pipefail

mode=${OPENCODE_GATE_MODE:-}
if [[ -z "$mode" ]]; then
  if [[ -n "${CI:-}" || -n "${GITHUB_ACTIONS:-}" ]]; then
    echo "opencode-gate: OPENCODE_GATE_MODE is unset in CI; set pre-commit or final" >&2
    exit 1
  fi
  mode=pre-commit
fi

if [[ "$mode" == "pre-commit" ]]; then
  files=$(git diff --cached --name-only --diff-filter=ACM)
else
  base=${OPENCODE_BASE_REF:-${GITHUB_BASE_REF:-main}}
  base=${base#origin/}
  base_ref="origin/${base}"
  if ! git rev-parse --verify --quiet "$base_ref" >/dev/null; then
    echo "opencode-gate: base ref $base_ref is missing; fetch it or set OPENCODE_BASE_REF" >&2
    exit 1
  fi
  files=$(git diff --name-only "$base_ref...HEAD" --diff-filter=ACM)
fi

php_files=$(printf '%s\n' "$files" | grep -E '\.php$' || true)
test_files=$(printf '%s\n' "$files" | grep -E '^tests/.*Test\.php$' || true)

if [[ -n "$php_files" ]]; then
  while IFS= read -r file; do php -l "$file" >/dev/null; done <<< "$php_files"
fi

if [[ "$mode" == "pre-commit" ]]; then
  if [[ -n "$php_files" ]]; then
    # shellcheck disable=SC2086
    vendor/bin/phpstan analyse --no-progress --memory-limit=2G $php_files
  fi
else
  vendor/bin/phpstan analyse --no-progress --memory-limit=2G
fi

if [[ -n "$test_files" ]]; then
  # shellcheck disable=SC2086
  vendor/bin/phpunit $test_files
fi

unformatted=$(gofmt -l .)
if [[ -n "$unformatted" ]]; then
  echo "gofmt needed:"
  echo "$unformatted"
  exit 1
fi

go vet ./...
go test ./...
