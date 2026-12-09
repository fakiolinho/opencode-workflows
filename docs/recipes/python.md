# Python

Copy [`examples/python/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/python/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Python 3.12 and runs the dependency install after the PR
checkout:

```yaml
setup-command: |
  python -m pip install --upgrade pip
  pip install -r requirements.txt
```

`scripts/opencode-gate.sh`:

```sh
ruff check .
pytest -q
```

Use `uv`, Poetry or pip-tools if the repo already does; keep the setup command
and gate in sync.

Policy ideas:

- type hints where the project already uses them
- tests for behaviour changes
- no generated caches or virtualenvs
