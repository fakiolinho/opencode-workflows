# Contract

## Actions

- `fakiolinho/opencode-workflows/review@v0.1.2`
- `fakiolinho/opencode-workflows/fix@v0.1.2`

## Caller requirements

The caller must:

- check out the repository before `review`
- check out with `fetch-depth: 0` before `fix`
- install the toolchain and start services before `fix`
- grant the permissions below
- provide `OPENROUTER_API_KEY`
- provide `.github/opencode-policy.md` (optional but recommended)
- provide `scripts/opencode-gate.sh` for `fix`

## Permissions

```yaml
review:
  permissions:
    checks: write
    contents: read
    pull-requests: write
    issues: write

fix:
  permissions:
    checks: write
    contents: write
    pull-requests: write
    issues: write
```

`issues: write` is needed because pull-request conversation comments use the
issues comments API.

## Gate script

Path: `scripts/opencode-gate.sh` by default, overridable with `gate-script`.

- Runs from the repository root.
- Exit 0 means pass; anything else blocks the commit/check.
- Receives `OPENCODE_GATE_MODE=pre-commit` from the hook.
- Receives `OPENCODE_GATE_MODE=final` from the agent’s final gate.
- Must not modify tracked files.
- Should use staged files in `pre-commit` mode and the PR/full scope in `final`
  mode.

The hook also rejects staged `.github/workflows/**` paths.

## Setup command

`setup-command` runs after the PR branch checkout and before the agent. Use it
for dependency install and migrations so the gate runs against the PR branch,
not the default branch.

Examples:

- Node: `npm ci`
- PHP: `composer install ... && php artisan migrate --force`
- Python: `pip install -r requirements.txt`
- Rust: `cargo fetch --locked`

## Policy file

`.github/opencode-policy.md` is appended to both prompts. It is the repo-local
review/fix policy. Keep it short and concrete.

## Checks

- `oc review` is created at the PR head, completes after the review.
- `oc fix` is created at the PR head, completes on the new head if the fix
  pushed commits.
- Both are advisory unless the repository makes them required.

## Access

- `require-write-access: true` checks the commenter’s collaborator permission.
- `allowed-users` is an optional comma-separated allowlist.
- If both are set, both must pass.

## Approval

- `approve: true` submits an approving review after a successful `oc fix`, once
  the review threads are resolved and the gate passed.
- The default `github-actions[bot]` review may not count toward required
  approvals. Pass a `github-token` from a collaborator or machine account with
  write access if it must count.
- An automated approval is a rubber stamp, not independent review.

## Limits

- `oc fix` supports same-repository pull requests only in v0.1.
- Fork PRs do not receive secrets and are not supported by the fix action.
- The workflow-edit guard is intentional; workflow changes stay with the
  maintainer.

## Versioning

- Tag releases (`v0.1.0`).
- Pin the action by tag or SHA.
- The upstream engine is pinned by SHA inside the actions.
