# FAQ

### Why not use `anomalyco/opencode/github` directly?

We do. It is the engine. This repository wraps it to add access control, check
runs, repo policy, gates, thread resolution and the workflow guard.

### Why not a gist?

A gist cannot be used with `uses:`. Fetching one at runtime is unpinned and a
supply-chain risk. A versioned action repository is the right unit.

### Why not fork the upstream action?

Forking means tracking the engine’s TypeScript, auth and GitHub event changes
forever. The wrapper only uses public inputs and GitHub APIs.

### Can `oc fix` edit workflows?

Not by default. The token lacks the App `workflows` permission and the hook
blocks it. Use a PAT/App token with that permission and remove the guard only if
you deliberately want automated workflow edits.

### Why does `oc review` pass with blocking findings?

The check reports that the review ran, not that the PR is approved. Make it
required only if you want a red check on findings; that is a policy decision.

### Does it work on forks?

`oc review` can read a fork diff but fork PRs do not get secrets. `oc fix` supports
same-repository PRs only in v0.1.

### Can `oc fix` approve the pull request?

Yes, with `approve: true`. It submits an approving review after a successful
fix. The default `github-actions[bot]` review may not count toward required
approvals; pass a `github-token` from a collaborator or machine account if it
must. It is a rubber stamp, not independent review.

### How do I add a new stack?

Copy the closest example, write `scripts/opencode-gate.sh`, add the policy
file, and keep the caller workflow thin.
