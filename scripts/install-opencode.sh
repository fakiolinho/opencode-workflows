#!/usr/bin/env bash
set -euo pipefail

version=$(cat "$(dirname "$0")/opencode-version")
# OpenCode v1.19.6 installer. Its platform detection also covers baseline and musl builds.
installer_ref=f4e363c8295fa90a03dddc451882fffe8fbce357
installer=$(mktemp)
trap 'rm -f "$installer"' EXIT
curl -fsSL --retry 3 "https://raw.githubusercontent.com/anomalyco/opencode/$installer_ref/install" -o "$installer"
bash "$installer" --version "$version" --no-modify-path
