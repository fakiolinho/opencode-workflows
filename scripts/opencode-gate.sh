#!/usr/bin/env bash
# opencode-workflows gate. Runs in pre-commit and final mode.
set -euo pipefail

"$(go env GOPATH)/bin/actionlint" .github/workflows/*.yml examples/*/opencode-review.yml
npx -y @action-validator/cli@0.6.0 review/action.yml
npx -y @action-validator/cli@0.6.0 fix/action.yml
shellcheck scripts/*.sh examples/*/opencode-gate.sh
python3 -m unittest discover -s tests -q
mkdocs build --strict
