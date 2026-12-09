# Python Django

Copy [`examples/django/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/django/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Python 3.12 and runs the dependency install after the PR
checkout.

`scripts/opencode-gate.sh`:

```sh
ruff check .
python manage.py makemigrations --check --dry-run
python manage.py test
```

Set `DJANGO_SETTINGS_MODULE` and database services in the caller if the project
needs them.

Policy ideas:

- no model change without a migration
- tests for behaviour changes
- keep settings and secrets out of the prompt
