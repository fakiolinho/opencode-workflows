#!/usr/bin/env bash
# Vite gate. Adapt the scripts to the repository.
set -euo pipefail

npm run lint
npm run typecheck
npm test -- --run
npm run build
