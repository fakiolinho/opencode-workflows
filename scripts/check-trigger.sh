#!/usr/bin/env bash
# Exit 0 when the comment body contains one of the trigger phrases as a word.
set -euo pipefail

body="${1:-}"
mentions="${2:-}"

shopt -s nocasematch
IFS=',' read -ra phrases <<< "$mentions"
for phrase in "${phrases[@]}"; do
  phrase="${phrase#"${phrase%%[![:space:]]*}"}"
  phrase="${phrase%"${phrase##*[![:space:]]}"}"
  [[ -n "$phrase" ]] || continue
  if [[ "$body" =~ (^|[^[:alnum:]_])${phrase}([^[:alnum:]_]|$) ]]; then
    exit 0
  fi
done
exit 1
