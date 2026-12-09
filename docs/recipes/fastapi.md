# Python FastAPI

Copy [`examples/fastapi/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/fastapi/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Python 3.12 and runs the dependency install after the PR
checkout.

`scripts/opencode-gate.sh`:

```sh
ruff check .
pytest -q
```

Add `mypy` or `pyright` if the project uses it.

Policy ideas:

- keep request/response models explicit
- tests for endpoint and service behaviour
- no secrets in fixtures or prompts
