#!/usr/bin/env bash
# Install the pre-commit gate and the workflow-edit guard.
set -euo pipefail

gate="${1:?gate script}"

cat > .git/hooks/pre-commit <<'SH'
#!/usr/bin/env bash
set -euo pipefail

if git diff --cached --name-only | grep -q '^\.github/workflows/'; then
  echo "refusing to commit .github/workflows changes; leave them for the maintainer" >&2
  exit 1
fi

gate="${OPENCODE_GATE_SCRIPT:-scripts/opencode-gate.sh}"
if [[ ! -f "$gate" ]]; then
  echo "gate script not found: $gate" >&2
  exit 1
fi
OPENCODE_GATE_MODE=pre-commit bash "$gate"
SH
chmod +x .git/hooks/pre-commit

echo "installed pre-commit gate: ${gate}"
