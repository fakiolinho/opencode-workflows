# OpenCode policy

This file is appended to both the `oc review` prompt and the `oc fix` prompt.
Replace these examples with the rules that matter for this repository.

## Review

- Put business logic in the existing service layer, not controllers or views.
- A behaviour change needs a test that fails without the change.
- Do not suggest a new framework or a crate/package split for a small change.
- Treat generated files, lockfiles and vendor directories as out of scope.
- Customer-facing text must not name internal engines or vendors.

## Fix

- Follow the existing patterns in the touched files.
- Keep the smallest change that addresses the comment.
- Let the installed pre-commit hook validate each commit.
- Do not edit `.github/workflows/**`; leave workflow changes for the maintainer.

## Skip

- `vendor/`
- `node_modules/`
- `dist/`
- generated lockfiles unless the change requires them
