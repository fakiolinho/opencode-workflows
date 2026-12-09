# Security

## Token model

- `review` uses `contents: read`, `checks: write`, `pull-requests: write`,
  `issues: write`.
- `fix` adds `contents: write`.
- The upstream engine receives `GITHUB_TOKEN` with `use_github_token: true`.
- A PAT or GitHub App token can be passed as `github-token`; it needs the same
  permissions.

## Automated approval

`approve: true` makes `oc fix` submit an approving review after the loop
finishes. It records that the threads were resolved and the gate passed; it is
not an independent review. The default `GITHUB_TOKEN` review may not count
toward required approvals, so use a token from a collaborator or machine
account when the approval must satisfy branch protection.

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

## Repo posture

OpenSSF Scorecard, zizmor and actionlint run in CI. See
[Repo posture](posture.md) for what they check, where the results are, and
what they do not prove.

## Supply chain

- The upstream action is pinned by SHA.
- Pin this action by tag or SHA in callers.
- Review changes to the gate script and policy file like any other code.
- The catalog/workflow guard is a hard stop, not a suggestion.

## Secrets

- `OPENROUTER_API_KEY` is required.
- Use repository or organisation secrets.
- Do not print secrets in gate scripts or prompts.
