# Security policy

Report security issues privately to the maintainer, not in a public issue.

## Scope

- the composite actions in `review/` and `fix/`
- the prompt templates and gate script
- the examples and docs

## Token model

The actions use the caller’s `GITHUB_TOKEN` by default. `oc fix` needs
`contents: write`; review needs `contents: read`. Workflow files are blocked by
the pre-commit guard.

Fork PRs do not receive secrets and are not supported by `oc fix` in v0.1.

## Pinning

Callers should pin `fakiolinho/opencode-workflows` by tag or SHA. The upstream
`anomalyco/opencode/github` action is pinned by SHA inside both actions.
