# OpenCode policy

## Review

- Keep the composite actions thin: repo policy belongs in the policy file or
  the gate, not in `review/action.yml` or `fix/action.yml`.
- A new input or contract change updates `README.md`, `docs/contract.md` and
  the examples.
- Do not add secrets, private URLs or company-specific rules to this public
  repository.
- Generated files (`site/`, `__pycache__/`, `.venv/`) are out of scope.

## Fix

- Follow the existing patterns in the touched files.
- Keep the smallest change that addresses the comment.
- Run `scripts/opencode-gate.sh` before committing.
- Do not edit `.github/workflows/**`; the shared guard blocks it.

## Skip

- `site/`
- `__pycache__/`
- `.venv/`
