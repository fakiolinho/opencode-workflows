#!/usr/bin/env bash
# Merge the pull request's base branch into its head.
#
# Usage: sync-base.sh <pr> <command-label> [push]
#
#   push=true (default)  push the merge commit to the pull request branch.
#   push=false           leave the merge local so the caller can gate it first.
#
# Sets merged=true|false on $GITHUB_OUTPUT. Refuses to resolve conflicts: it
# aborts the merge, lists the files, and leaves the branch untouched.
set -euo pipefail

PR="${1:?pull request number}"
COMMAND="${2:-oc fix}"
PUSH="${3:-true}"

cross=$(gh pr view "$PR" --json isCrossRepository --jq .isCrossRepository)
if [ "$cross" = "true" ]; then
  echo "::notice::${COMMAND}: fork pull requests are not synced."
  exit 0
fi

base=$(gh pr view "$PR" --json baseRefName --jq .baseRefName)
branch=$(gh pr view "$PR" --json headRefName --jq .headRefName)

git fetch origin "$base" "$branch" --quiet
if git merge-base --is-ancestor "origin/$base" HEAD; then
  echo "Already contains origin/$base."
  if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "merged=false" >> "$GITHUB_OUTPUT"
  fi
  exit 0
fi

if ! git \
  -c user.name="github-actions[bot]" \
  -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  merge --no-edit "origin/$base"; then
  files=$(git diff --name-only --diff-filter=U | sed 's/^/  - /')
  git merge --abort 2>/dev/null || true
  body=$(
    cat <<EOF
**${COMMAND}** could not sync this pull request with \`${base}\`: the merge conflicts.

${files}

Nothing was pushed. Resolve the conflict on the branch, push, and comment
\`${COMMAND}\` again.
EOF
  )
  gh pr comment "$PR" --body "$body" >/dev/null || true
  echo "::error::${COMMAND}: merging origin/${base} conflicts."
  exit 1
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "merged=true" >> "$GITHUB_OUTPUT"
fi

if [ "$PUSH" = "true" ]; then
  if ! git push origin "HEAD:${branch}"; then
    body=$(
      cat <<EOF
**${COMMAND}** synced \`${base}\` locally, but the push to \`${branch}\` failed
because the branch moved. Nothing was pushed. Comment \`${COMMAND}\` again.
EOF
    )
    gh pr comment "$PR" --body "$body" >/dev/null || true
    echo "::error::${COMMAND}: the push failed; the branch moved."
    exit 1
  fi
  echo "Pushed the sync with origin/${base}."
fi
