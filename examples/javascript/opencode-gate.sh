#!/usr/bin/env bash
# Node gate. Adapt the scripts to the repository.
set -euo pipefail

npm run lint
npm test -- --runInBand
npm run build
