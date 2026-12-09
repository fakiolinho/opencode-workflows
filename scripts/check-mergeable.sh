#!/usr/bin/env bash
# Refuse to run on a pull request that conflicts with its base.
#
# Usage: check-mergeable.sh <pr> <command-label> <allow-conflicting>
#
# Exit 0 to proceed. Exit 10 when the pull request conflicts: a comment
# explaining why and what to do has been posted. Anything else (the API is
# unreachable, GitHub has not computed mergeability yet) proceeds, because a
# guard must not become a second source of ambiguity.
set -euo pipefail

PR="${1:?pull request number}"
COMMAND="${2:-oc}"
ALLOW="${3:-false}"

if [ "$ALLOW" = "true" ]; then
  exit 0
fi

mergeable=$(gh pr view "$PR" --json mergeable --jq .mergeable 2>/dev/null || echo UNKNOWN)
if [ "$mergeable" != "CONFLICTING" ]; then
  exit 0
fi

base=$(gh pr view "$PR" --json baseRefName --jq .baseRefName 2>/dev/null || echo main)

body=$(
  cat <<EOF
**${COMMAND}** did not start: this pull request conflicts with its base branch (\`${base}\`).

Why this is refused rather than attempted:

- A conflicting pull request has no merge commit, so **no CI checks are created for it** — you would be waiting for a signal that will never arrive.
- A review or fix would be written against a diff that \`${base}\` has already moved past, so its findings and commits would be about code that no longer exists in that shape.
- Nothing was changed by this run.

What to do:

1. Rebase the branch: \`git fetch origin ${base} && git rebase origin/${base}\`, and resolve the conflicts.
2. Push, and confirm the pull request says **Mergeable** and a CI run appears.
3. Comment \`${COMMAND}\` again — it will run against the current diff.

Set \`allow-conflicting: true\` only if you deliberately want to run against a stale diff.
EOF
)

gh pr comment "$PR" --body "$body" >/dev/null || true
echo "::notice::${COMMAND} skipped: the pull request conflicts with ${base}. Rebase it first."
exit 10