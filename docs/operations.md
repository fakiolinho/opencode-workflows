# Operations

## Rollout

1. Add `OPENROUTER_API_KEY` to the repository or organisation.
2. Copy an example workflow to `.github/workflows/opencode-review.yml`.
3. Optionally copy [`examples/opencode-help.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/opencode-help.yml) to `.github/workflows/opencode-help.yml` for `oc help`.
4. Add `.github/opencode-policy.md`.
5. Add `scripts/opencode-gate.sh` and make it pass on `main`.
6. Comment `oc review` (or `oc run`) on a small PR.
7. After the review, comment `oc fix`.
8. Once green, make `oc review`/`oc fix` required checks if you want them to
   block merges.

## Upgrading

- Pin `@v0.2.0` or a SHA.
- Read the release notes and diff before moving the tag.
- Update all callers together if the contract changes.

## Troubleshooting

### `oc review` fails at startup

Check the job permissions, the `OPENROUTER_API_KEY` secret and whether the
commenter has write access.

### `oc run` or `oc fix` did not start (conflicting pull request)

The comment names the base branch and says the pull request conflicts with it.
That is deliberate: a conflicting pull request has no merge commit, so CI
creates no checks for it either, and a review or fix would be written against
a diff the base has already moved past.

Queue the rebase workflow: rebase onto the base, resolve, push, confirm the pull
request is Mergeable and CI has started, then comment `oc fix` (or `oc run`)
again. `allow-conflicting: true` bypasses the guard.

### `oc fix` stops on a sync conflict

The pull request was mergeable when `oc fix` started, but the base moved during
the run. `oc fix` aborts the merge, lists the files and pushes nothing. Resolve
the conflict on the branch, push, and comment `oc fix` again. It never resolves
conflicts for you.

### `oc fix` is behind the base again

`oc fix` merges the base before the agent and again before the final check.
The second sync only runs when the base moved; it reruns the final gate and
pushes the merge without force. If the gate fails, nothing is pushed.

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

It runs after the PR branch checkout and the base sync. Make sure services are
healthy and the command is safe to run twice.

### The fix check is on the old SHA

The wrapper creates a completed check on the new head when the fix pushes. If
the check is missing, look at the workflow run logs.

## Cost and time

- Review timeout: 10 minutes.
- Fix timeout: 30 minutes.
- The review prompt asks for 5 minutes and at most 8 inline comments.
- The fix gate can be the slowest part; keep it incremental in pre-commit mode.
