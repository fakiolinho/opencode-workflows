#!/usr/bin/env bash
# FastAPI gate. Adapt the package layout and test command to the repository.
set -euo pipefail

ruff check .
pytest -q
