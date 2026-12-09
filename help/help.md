<!-- oc-help -->
### OpenCode commands

Comment one of these on a pull request. Only people with write access can
trigger them.

| Command | What it does |
| --- | --- |
| `oc review` | Reviews the diff, posts inline findings and an `oc review` check. |
| `oc run` | Alias for `oc review`. |
| `oc fix` | Syncs the branch with its base, works through the review threads, runs the repo gate, commits and pushes each fix, replies with the commit, and resolves the threads it addressed. It also resolves bot threads that are outdated or superseded by a newer duplicate finding. |
| `oc help` | Posts or updates this comment. |

`oc fix` stops before changing anything when the pull request conflicts with
its base, and posts the conflicting files. It never resolves a thread with a
human reply, and it leaves `.github/workflows/**` to the maintainer.

**Options** are set in `.github/workflows/opencode-review.yml`, not on the
command line:

| Input | Default | Meaning |
| --- | --- | --- |
| `model` | DeepSeek | The OpenCode model. |
| `policy-file` | `.github/opencode-policy.md` | Repo-local review and fix policy. |
| `extra-prompt` | empty | Extra instructions for the agent. |
| `gate-script` | `scripts/opencode-gate.sh` | The repo-owned gate that must pass. |
| `setup-command` | empty | Runs after checkout and sync, before the agent. |
| `update` | `true` | `oc fix` syncs the branch with its base. |
| `resolve-stale` | `true` | `oc fix` resolves outdated or superseded bot threads. |
| `require-write-access` | `true` | Only collaborators with write access may trigger. |
| `allowed-users` | empty | Optional comma-separated allowlist. |
| `allow-conflicting` | `false` | Run against a conflicting diff (not recommended). |
