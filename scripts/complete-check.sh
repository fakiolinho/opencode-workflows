#!/usr/bin/env bash
# Complete a check run and, if the branch moved, add the result on the new head.
set -euo pipefail

name="${1:?name}"
id="${2:?id}"
sha="${3:-}"
pr="${4:?pr}"
job_status="${5:-failure}"

details_url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"
case "$job_status" in
  success)
    conclusion=success
    summary="Finished; see the pull request."
    ;;
  cancelled)
    conclusion=cancelled
    summary="Cancelled."
    ;;
  *)
    conclusion=failure
    summary="Failed; see the pull request comment and the run logs."
    ;;
esac

complete=$(jq -n \
  --arg conclusion "$conclusion" \
  --arg summary "$summary" \
  --arg url "$details_url" \
  '{status: "completed", conclusion: $conclusion, details_url: $url, output: {title: "OpenCode", summary: $summary}}')
echo "$complete" | gh api --method PATCH "repos/${GITHUB_REPOSITORY}/check-runs/${id}" --input -

new_sha=$(gh api "repos/${GITHUB_REPOSITORY}/pulls/${pr}" --jq .head.sha)
if [[ -n "$sha" && "$new_sha" != "$sha" ]]; then
  jq -n \
    --arg name "$name" \
    --arg sha "$new_sha" \
    --arg conclusion "$conclusion" \
    --arg summary "$summary" \
    --arg url "$details_url" \
    '{name: $name, head_sha: $sha, status: "completed", conclusion: $conclusion, details_url: $url, output: {title: "OpenCode", summary: $summary}}' \
    | gh api --method POST "repos/${GITHUB_REPOSITORY}/check-runs" --input -
fi
