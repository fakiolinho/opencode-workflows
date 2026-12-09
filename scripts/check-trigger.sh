#!/usr/bin/env bash
# Exit 0 when the comment body contains one of the trigger phrases as a word.
set -euo pipefail

body="${1:-}"
mentions="${2:-}"

escape_regex() {
  printf '%s' "$1" | sed 's/[][\\.^$*+?(){}|]/\\&/g'
}

shopt -s nocasematch
IFS=',' read -ra phrases <<< "$mentions"
for phrase in "${phrases[@]}"; do
  phrase="${phrase#"${phrase%%[![:space:]]*}"}"
  phrase="${phrase%"${phrase##*[![:space:]]}"}"
  [[ -n "$phrase" ]] || continue
  pattern=$(escape_regex "$phrase")
  if [[ "$body" =~ (^|[^[:alnum:]_])${pattern}([^[:alnum:]_]|$) ]]; then
    exit 0
  fi
done
exit 1
