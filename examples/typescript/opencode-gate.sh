#!/usr/bin/env bash
# TypeScript gate. Adapt the scripts to the repository.
set -euo pipefail

npm run lint
npm run typecheck
npm test -- --runInBand
npm run build
