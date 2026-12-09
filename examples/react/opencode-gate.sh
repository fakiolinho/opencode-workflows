#!/usr/bin/env bash
# React (Vite/CRA) gate. Adapt the scripts to the repository.
set -euo pipefail

npm run lint
npm test -- --watchAll=false
npm run build
