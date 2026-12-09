#!/usr/bin/env bash
# Next.js gate. Adapt the scripts to the repository.
set -euo pipefail

npm run lint
npm run test
npm run build
