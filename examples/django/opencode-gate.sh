#!/usr/bin/env bash
# Django gate. Adapt settings and the test command to the repository.
set -euo pipefail

ruff check .
python manage.py makemigrations --check --dry-run
python manage.py test
