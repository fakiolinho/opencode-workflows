#!/usr/bin/env bash
# Create an in-progress check run and expose id/sha to later steps.
set -euo pipefail

name="${1:?name}"
title="${2:?title}"
summary="${3:?summary}"
pr="${4:?pr}"

sha=$(gh api "repos/${GITHUB_REPOSITORY}/pulls/${pr}" --jq .head.sha)
id=$(jq -n --arg sha "$sha" --arg name "$name" --arg title "$title" --arg summary "$summary" '{
  name: $name,
  head_sha: $sha,
  status: "in_progress",
  output: { title: $title, summary: $summary }
}' | gh api --method POST "repos/${GITHUB_REPOSITORY}/check-runs" --input - --jq .id)

echo "id=${id}" >> "$GITHUB_OUTPUT"
echo "sha=${sha}" >> "$GITHUB_OUTPUT"
