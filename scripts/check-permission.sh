#!/usr/bin/env bash
# Require the commenter to be allowed to trigger the action.
set -euo pipefail

author="${1:?author}"
require_write="${2:-true}"
allowed_users="${3:-}"

if [[ -n "$allowed_users" ]]; then
  case ",${allowed_users// /}," in
    *",${author},"*) ;;
    *)
      echo "::error::${author} is not in the allowed-users list." >&2
      exit 1
      ;;
  esac
fi

if [[ "$require_write" == "true" ]]; then
  permission=$(gh api "repos/${GITHUB_REPOSITORY}/collaborators/${author}/permission" --jq .permission 2>/dev/null || echo none)
  case "$permission" in
    admin|maintain|write) ;;
    *)
      echo "::error::${author} has ${permission} access; write access is required." >&2
      exit 1
      ;;
  esac
fi

echo "Triggered by ${author}."
