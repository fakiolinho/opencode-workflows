# Architecture

```text
opencode github run                   engine
              ↑
fakiolinho/opencode-workflows         harness
  review/action.yml
  fix/action.yml
  help/action.yml
              ↑
repo caller workflow                  policy
  services, toolchain, gate, rules
```

## Engine

The upstream CLI owns the OpenCode session, GitHub event context, comments,
commit/push and authentication. Both actions use the CLI release in `scripts/opencode-version` and the upstream installer pinned by commit SHA.

## Harness

The composite actions add what the engine does not provide:

- collaborator/allowlist check
- comment reaction
- `oc review` / `oc fix` check runs
- shared prompt skeleton and repo policy injection
- pre-commit gate and workflow-edit guard
- per-thread commit → reply with links → resolve
- base sync before and after the fix, without force-push
- outdated/superseded bot thread cleanup
- `oc help` with one updatable command comment

## Policy

The caller keeps:

- job permissions and timeouts
- `services` (Postgres/Redis/etc.)
- toolchain setup
- `scripts/opencode-gate.sh`
- `.github/opencode-policy.md`
- the repo’s review/fix rules

## `oc review`

1. Commenter triggers `oc review` (`oc run` is an alias).
2. The wrapper checks access, reacts, starts `oc review`.
3. The engine reviews the diff and posts inline findings.
4. The wrapper completes the check.
5. The engine posts the linked summary.

## `oc fix`

1. Commenter triggers `oc fix`.
2. The wrapper checks access, checks out the PR head, syncs the base branch
   (merge, no force), runs `setup-command`, installs the gate and starts
   `oc fix`.
3. The engine works through unresolved threads one at a time.
4. Each fix is gated by the pre-commit hook, committed, pushed, replied to and
   resolved.
5. If the base moved again, the wrapper merges it, reruns the gate and pushes
   the merge.
6. The wrapper resolves outdated or superseded bot threads, then completes the
   check on the new head.

## `oc help`

1. Commenter triggers `oc help`.
2. The wrapper checks access, reacts, and posts or updates one help comment.
3. The help comment lists the commands and the caller options.
