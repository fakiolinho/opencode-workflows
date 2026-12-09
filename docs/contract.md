# Contract

## Actions

- `fakiolinho/opencode-workflows/review@v0.2.0`
- `fakiolinho/opencode-workflows/fix@v0.2.0`
- `fakiolinho/opencode-workflows/help@v0.2.0`

## Caller requirements

The caller must:

- check out the repository before `review`
- check out with `fetch-depth: 0` before `fix`
- install the toolchain and start services before `fix`
- grant the permissions below
- provide `OPENROUTER_API_KEY` for `review` and `fix` (not `help`)
- provide `.github/opencode-policy.md` (optional but recommended)
- provide `scripts/opencode-gate.sh` for `fix`

`help` needs no checkout and no OpenRouter key; it only posts or updates one
comment.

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

help:
  permissions:
    contents: read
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

Default to `pre-commit` when `OPENCODE_GATE_MODE` is unset locally; in CI, fail
closed when the mode is missing. In final mode, derive the base from
`OPENCODE_BASE_REF` or `GITHUB_BASE_REF` (default `main`; `origin/<branch>` is
also accepted) and fail if the ref is missing; do not silently check nothing.
Run full static analysis in final mode and limit it to changed files only in
pre-commit mode.

The hook also rejects staged `.github/workflows/**` paths.

## Setup command

`setup-command` runs after the PR branch checkout and the base sync, before the
agent. Use it for dependency install and migrations so the gate runs against the
PR branch, not the default branch.

Examples:

- Node: `npm ci`
- PHP: `composer install ... && php artisan migrate --force`
- Python: `pip install -r requirements.txt`
- Rust: `cargo fetch --locked`

`setup-command` runs with the job's token and secrets and executes repository
code. Treat the PR branch as trusted; it is a same-repository PR.

`github-token` is used for the `gh` API calls. The `git push` uses the token
from the caller's `actions/checkout`; pass the same token to the checkout if
you need a different push identity.

## Base sync and stale threads

`fix` merges the base branch into the PR head before the agent and again before
the final check (the second time only if the base moved). A clean merge is
pushed without force. A conflict aborts the merge, lists the files and stops
without changing the branch; it never resolves conflicts.

After a successful fix, `fix` resolves bot-authored threads that are outdated
or superseded by a newer duplicate finding. It never resolves a thread with a
human reply. `update: false` and `resolve-stale: false` opt out.

## Policy file

`.github/opencode-policy.md` is appended to both prompts. It is the repo-local
review/fix policy. Keep it short and concrete.

## Checks

- `oc review` is created at the PR head, completes after the review.
- `oc fix` is created at the PR head, completes on the new head if the fix
  pushed commits.
- The fix action checks out the PR head as a local branch with its upstream;
  callers do not need their own checkout step.
- Both are advisory unless the repository makes them required.

## Access

- `require-write-access: true` checks the commenter’s collaborator permission.
- `allowed-users` is an optional comma-separated allowlist.
- A pull request marked `CONFLICTING` is refused before anything runs, by both
  `oc review`/`oc run` and `oc fix`: the action posts a comment naming the base
  branch, explains that no CI runs on a conflicting pull request, gives the
  rebase commands and asks to re-run the comment afterwards. `allow-conflicting:
  true` opts out.
- If both are set, both must pass.
- Trigger phrases are matched on word boundaries; `doc review` does not start
  a review.

## Limits

- `oc fix` supports same-repository pull requests only in v0.1.
- Fork PRs do not receive secrets and are not supported by the fix action.
- The workflow-edit guard is intentional; workflow changes stay with the
  maintainer.

## Versioning

- Tag releases (`v0.1.0`).
- Pin the action by tag or SHA.
- The upstream engine is pinned by SHA inside the actions.
