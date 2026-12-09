# Operations

## Rollout

1. Add `OPENROUTER_API_KEY` to the repository or organisation.
2. Copy an example workflow to `.github/workflows/opencode-review.yml`.
3. Add `.github/opencode-policy.md`.
4. Add `scripts/opencode-gate.sh` and make it pass on `main`.
5. Comment `oc review` (or `oc run`) on a small PR.
6. After the review, comment `oc fix`.
7. Once green, make `oc review`/`oc fix` required checks if you want them to
   block merges.

## Upgrading

- Pin `@v0.1.4` or a SHA.
- Read the release notes and diff before moving the tag.
- Update all callers together if the contract changes.

## Troubleshooting

### `oc review` fails at startup

Check the job permissions, the `OPENROUTER_API_KEY` secret and whether the
commenter has write access.

### `oc fix` did not start (conflicting pull request)

The comment says the pull request conflicts with its base. Rebase the branch
onto the base, push, then comment `oc fix` again. The guard exists because a
fix written against a conflicting diff edits code the base has already moved,
and the resulting commit cannot merge. `allow-conflicting: true` bypasses it.

### `oc fix` cannot push

The token needs `contents: write`. Workflow files are blocked by design.

### `oc fix` gate fails

Run the same command locally:

```sh
OPENCODE_GATE_MODE=pre-commit bash scripts/opencode-gate.sh
OPENCODE_GATE_MODE=final bash scripts/opencode-gate.sh
```

The pre-commit hook blocks the commit; the agent should fix the cause.

### `setup-command` fails

It runs after the PR branch checkout. Make sure services are healthy and the
command is safe to run twice.

### The fix check is on the old SHA

The wrapper creates a completed check on the new head when the fix pushes. If
the check is missing, look at the workflow run logs.

## Cost and time

- Review timeout: 10 minutes.
- Fix timeout: 30 minutes.
- The review prompt asks for 5 minutes and at most 8 inline comments.
- The fix gate can be the slowest part; keep it incremental in pre-commit mode.
