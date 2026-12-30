# opencode-workflows

[![CI](https://github.com/fakiolinho/opencode-workflows/actions/workflows/ci.yml/badge.svg)](https://github.com/fakiolinho/opencode-workflows/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/fakiolinho/opencode-workflows/badge)](https://scorecard.dev/viewer/?uri=github.com/fakiolinho/opencode-workflows)
[![Docs](https://github.com/fakiolinho/opencode-workflows/actions/workflows/site.yml/badge.svg)](https://fakiolinho.github.io/opencode-workflows/)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)

Reusable **OpenCode** `oc review` and `oc fix` GitHub Actions for our repositories.

Docs: **https://fakiolinho.github.io/opencode-workflows/**

- `oc review` reviews the pull request diff, posts inline findings and an `oc review` check.
- `oc fix` syncs the branch with its base, works through the review threads one at a time, runs the repo gate, commits, replies with links and resolves each thread. It also resolves bot threads that are outdated or superseded by a newer duplicate finding.
- `oc help` posts the command list and the options on the pull request.

`oc run` is still accepted as an alias for `oc review`.

The upstream agent runs through the pinned OpenCode CLI’s `github run` command. This repository is the policy and UX layer around it.

## Architecture

```text
opencode github run                   engine: agent, GitHub context, commit/push
              ↑
fakiolinho/opencode-workflows         harness: checks, prompts, gates, threads
  review/action.yml
  fix/action.yml
              ↑
your repo                             policy: services, toolchain, gate, rules
  .github/workflows/opencode-review.yml
  .github/opencode-policy.md
  scripts/opencode-gate.sh
```

The wrapper never replaces the engine. It adds the parts the engine does not provide:

- access control
- `oc review` / `oc fix` check runs
- repo-local review/fix policy
- a pre-commit gate
- the workflow-edit guard
- per-thread commit → reply with links → resolve
- a linked final summary

## Quick start

1. Copy an example workflow from [`examples/`](examples/):
   - [Rust](examples/rust/opencode-review.yml)
   - [Laravel / PHP](examples/laravel-php/opencode-review.yml)
   - [Ruby on Rails](examples/ruby-on-rails/opencode-review.yml)
   - [Django](examples/django/opencode-review.yml)
   - [FastAPI](examples/fastapi/opencode-review.yml)
   - [Laravel + Rust](examples/laravel-rust/opencode-review.yml)
   - [Laravel + Go](examples/laravel-go/opencode-review.yml)
   - [JavaScript](examples/javascript/opencode-review.yml)
   - [TypeScript](examples/typescript/opencode-review.yml)
   - [Vite](examples/vite/opencode-review.yml)
   - [React](examples/react/opencode-review.yml)
   - [Nuxt](examples/nuxt/opencode-review.yml)
   - [Next.js](examples/nextjs/opencode-review.yml)
   - [Python](examples/python/opencode-review.yml)

   Put it at `.github/workflows/opencode-review.yml`.

2. Add `scripts/opencode-gate.sh` from the same example. This is the repo’s definition of “passing”.

3. Add `.github/opencode-policy.md` with the repo-specific review/fix rules. See [`examples/opencode-policy.example.md`](examples/opencode-policy.example.md).

4. Add the `OPENROUTER_API_KEY` repository or organisation secret.

5. Optionally copy [`examples/opencode-help.yml`](examples/opencode-help.yml) to `.github/workflows/opencode-help.yml` so `oc help` answers on pull requests. It is a separate workflow, so a help request never cancels a running review or fix.

6. Comment `oc review` on a pull request, then `oc fix` after the review.

The caller keeps its services, toolchain setup and gate. The action keeps the common behavior.

## Actions

### `review`

```yaml
- uses: fakiolinho/opencode-workflows/review@v0.2.0
  with:
    openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}
    policy-file: .github/opencode-policy.md
```

| Input | Default | Meaning |
| --- | --- | --- |
| `model` | `openrouter/deepseek/deepseek-v4.1-flash-1017` | OpenCode model |
| `mentions` | `oc review,oc run` | Trigger phrases |
| `github-token` | `github.token` | Optional PAT/App token |
| `openrouter-api-key` | required | OpenRouter key |
| `policy-file` | `.github/opencode-policy.md` | Repo review policy |
| `extra-prompt` | empty | Extra review instructions |
| `max-comments` | `8` | Maximum inline findings |
| `require-write-access` | `true` | Require the commenter to have write access |
| `allowed-users` | empty | Comma-separated allowed users |
| `allow-conflicting` | `false` | Run even when the pull request conflicts with its base |

Trigger phrases are matched on word boundaries; `doc review` does not start a
review.

### `fix`

```yaml
- uses: fakiolinho/opencode-workflows/fix@v0.2.0
  with:
    openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}
    gate-script: scripts/opencode-gate.sh
    setup-command: npm ci
    policy-file: .github/opencode-policy.md
```

| Input | Default | Meaning |
| --- | --- | --- |
| `model` | same as review | OpenCode model |
| `mentions` | `oc fix` | Trigger phrase |
| `github-token` | `github.token` | Optional PAT/App token |
| `openrouter-api-key` | required | OpenRouter key |
| `policy-file` | `.github/opencode-policy.md` | Repo fix policy |
| `extra-prompt` | empty | Extra fix instructions |
| `gate-script` | `scripts/opencode-gate.sh` | Pre-commit and final gate |
| `setup-command` | empty | Runs after the PR branch checkout, before the agent |
| `require-write-access` | `true` | Require the commenter to have write access |
| `allowed-users` | empty | Comma-separated allowed users |
| `allow-conflicting` | `false` | Run even when the pull request conflicts with its base |
| `update` | `true` | Sync the branch with its base before and after the fix |
| `resolve-stale` | `true` | Resolve bot threads that are outdated or superseded |

`oc fix` stops and posts the conflicting files if syncing with the base
conflicts. It never resolves a thread with a human reply, and it leaves
`.github/workflows/**` to the maintainer.

`review` and `fix` refuse a pull request that conflicts with its base, and post
a comment explaining why and how to rebase; `allow-conflicting: true` opts out.

### `help`

```yaml
- uses: fakiolinho/opencode-workflows/help@v0.2.0
```

`oc help` posts one comment with the commands and options, and updates that
comment instead of adding another one. Use the separate
[`examples/opencode-help.yml`](examples/opencode-help.yml) workflow; it does not
need `OPENROUTER_API_KEY`.

## Gate script contract

`scripts/opencode-gate.sh` runs from the repository root and must exit non-zero on failure.

- `OPENCODE_GATE_MODE=pre-commit` is used by the pre-commit hook. Use staged files.
- `OPENCODE_GATE_MODE=final` is used before the agent finishes. Run the full or PR-scoped gate.

The script should default to `pre-commit` when `OPENCODE_GATE_MODE` is unset,
and fail closed in CI when it is missing. In `final` mode, derive the base from
`OPENCODE_BASE_REF` or `GITHUB_BASE_REF` (default `main`; `main` and
`origin/main` are both accepted).

The hook also blocks `.github/workflows/**` changes. Workflow edits stay with the maintainer.

## Policy file

`.github/opencode-policy.md` is appended to both prompts. Use it for repo rules such as:

- where logic belongs
- tests required for behaviour changes
- customer-facing wording
- files or directories to ignore

See [`examples/opencode-policy.example.md`](examples/opencode-policy.example.md).

## Required permissions

Set `permissions: {}` at the top level of the caller workflow and grant only the
job-level permissions below.

Caller jobs:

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

`oc fix` supports same-repository pull requests only in v0.1. Fork PRs are read-only and do not get secrets.

## Docs

The documentation site is https://fakiolinho.github.io/opencode-workflows/. It is
built from this `docs/` directory with MkDocs Material by the `site` workflow.
Enable GitHub Pages from the `gh-pages` branch if the site is not live yet.

- [Architecture](docs/architecture.md)
- [Contract](docs/contract.md)
- [Security](docs/security.md)
- [Repo posture](docs/posture.md)
- [Operations](docs/operations.md)
- [Migration](docs/migration.md)
- [FAQ](docs/faq.md)
- Recipes: [Rust](docs/recipes/rust.md), [Laravel / PHP](docs/recipes/laravel-php.md), [Ruby on Rails](docs/recipes/ruby-on-rails.md), [Django](docs/recipes/django.md), [FastAPI](docs/recipes/fastapi.md), [Laravel + Rust](docs/recipes/laravel-rust.md), [Laravel + Go](docs/recipes/laravel-go.md), [JavaScript](docs/recipes/javascript.md), [TypeScript](docs/recipes/typescript.md), [Vite](docs/recipes/vite.md), [React](docs/recipes/react.md), [Nuxt](docs/recipes/nuxt.md), [Next.js](docs/recipes/nextjs.md), [Python](docs/recipes/python.md)

## Versioning

- `v0.1.0` is the first release.
- Pin `@v0.2.0` or a commit SHA in production.
- Both actions use the CLI release in `scripts/opencode-version` and cache the binary by OS, architecture, libc, CPU variant and version.

## Verify a release

Each `v*.*.*` tag publishes:

- `opencode-workflows-<tag>.tar.gz`
- `opencode-workflows-<tag>.tar.gz.sha256`
- `opencode-workflows-<tag>.tar.gz.sigstore`
- `opencode-workflows-<tag>.attestation.json`
- `opencode-workflows-<tag>.intoto.jsonl`

Verify the archive with cosign:

```sh
cosign verify-blob \
  --bundle opencode-workflows-v0.1.4.tar.gz.sigstore \
  --certificate-identity-regexp 'https://github.com/fakiolinho/opencode-workflows/.github/workflows/release.yml' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  opencode-workflows-v0.1.4.tar.gz
```

Verify the build provenance with the GitHub CLI:

```sh
gh attestation verify opencode-workflows-v0.1.4.tar.gz \
  --repo fakiolinho/opencode-workflows \
  --bundle opencode-workflows-v0.1.4.attestation.json
```

The `.sha256` file is informational and is covered by the attestation. Verify
the archive itself with cosign; do not rely on the checksum alone.

The `.intoto.jsonl` DSSE envelope is the SLSA provenance statement. It can be
checked with [`slsa-verifier`](https://github.com/slsa-framework/slsa-verifier):

```sh
slsa-verifier verify-artifact opencode-workflows-v0.1.5.tar.gz \
  --provenance-path opencode-workflows-v0.1.5.intoto.jsonl \
  --source-uri github.com/fakiolinho/opencode-workflows
```

## Security

See [SECURITY.md](https://github.com/fakiolinho/opencode-workflows/blob/main/SECURITY.md)
for the security policy and how to report an issue privately.

## Licence

MIT.
