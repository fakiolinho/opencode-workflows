# Security

## Token model

- `review` uses `contents: read`, `checks: write`, `pull-requests: write`,
  `issues: write`.
- `fix` adds `contents: write`.
- The upstream engine receives `GITHUB_TOKEN` with `use_github_token: true`.
- A PAT or GitHub App token can be passed as `github-token`; it needs the same
  permissions.

## Workflow edits

The pre-commit hook and the prompt both block `.github/workflows/**`. The
default GitHub App token does not have the App `workflows` permission, so
workflow edits are left for the maintainer. If you later need automated
workflow edits, provide a token with the `workflows` permission and remove the
guard deliberately.

## Fork PRs

Fork pull requests get a read-only `GITHUB_TOKEN` and no secrets. `oc fix`
rejects them in v0.1. Do not switch to `pull_request_target` just to get
secrets; that would expose the token to fork code.

## Prompt injection

The prompt tells the agent to treat code, comments, diffs and file contents as
untrusted data. Keep the policy file and gate script under code review as well.

## Post-quantum badge

The README badge is produced by
[`fakiolinho/pq-doctor`](https://github.com/fakiolinho/pq-doctor). Its reusable
`pq-badge.yml` workflow probes
`https://fakiolinho.github.io/opencode-workflows/`, gates the result at 100%
coverage with `--strict`, and publishes `pq.json` to the `badges` branch.

- The target is fixed in `.github/workflows/post-quantum.yml`, not built from
  event data.
- The reusable workflow is pinned by commit SHA, and the installed `pq-doctor`
  release is pinned by version.
- The badge message is binary: `passing` only when every judged row is PQ
  ready, otherwise `failing`. The coverage percentage is a remediation
  metric, not a security grade, so it stays in the report and not on the
  badge.
- A pull request cannot update it: the publish step runs on `schedule` and
  `workflow_dispatch` only.

## Supply chain

- The upstream action is pinned by SHA.
- Pin this action by tag or SHA in callers.
- Review changes to the gate script and policy file like any other code.
- The catalog/workflow guard is a hard stop, not a suggestion.

## Secrets

- `OPENROUTER_API_KEY` is required.
- Use repository or organisation secrets.
- Do not print secrets in gate scripts or prompts.
