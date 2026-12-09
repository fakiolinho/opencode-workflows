#!/usr/bin/env bash
# Post the command help on a pull request, or update the existing help comment.
#
# Usage: help-comment.sh <pr> <body-file>
#
# The body file starts with <!-- oc-help -->, so a second `oc help` edits the
# same comment instead of adding another one.
set -euo pipefail

PR="${1:?pull request number}"
BODY_FILE="${2:?help body file}"
MARKER="<!-- oc-help -->"

id=$(
  gh api --paginate "repos/${GITHUB_REPOSITORY}/issues/${PR}/comments" \
    --jq ".[] | select(.user.login | test(\"^(github-actions|opencode-workflows)(\\\\[bot\\\\])?$\")) | select(.body | contains(\"${MARKER}\")) | .id" \
    2>/dev/null | tail -1
)

if [ -n "$id" ]; then
  body=$(cat "$BODY_FILE")
  gh api --method PATCH "repos/${GITHUB_REPOSITORY}/issues/comments/${id}" \
    -f body="$body" >/dev/null
  echo "Updated the help comment."
else
  gh pr comment "$PR" --body-file "$BODY_FILE" >/dev/null
  echo "Posted the help comment."
fi
