#!/usr/bin/env bash
# Python gate. Adapt the commands to the repository.
set -euo pipefail

ruff check .
pytest -q
