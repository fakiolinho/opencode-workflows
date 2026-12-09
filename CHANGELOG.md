# Changelog

## [Unreleased]

## [0.2.0] - 2026-12-09

### Added

- `oc help`: posts one comment with the commands and options, and updates it
  instead of adding another. It runs from a separate workflow, needs no
  OpenRouter key, and never cancels a running review or fix.
- `oc fix` merges the base branch into the PR head before the agent and again
  before the final check if the base moved. The merge is never forced; a
  conflict aborts and lists the files without pushing. `update: false` opts
  out.
- `oc fix` resolves bot-authored threads that are outdated or superseded by a
  newer duplicate finding, and never resolves a thread with a human reply.
  `resolve-stale: false` opts out.
- `oc review`/`oc run` and `oc fix` refuse a pull request that conflicts with
  its base. They post one comment naming the base branch, explaining that no CI
  runs on a conflicting pull request, giving the rebase commands and asking for
  the comment again afterwards, then stop before checkout. Previously `oc fix`
  pushed a fix written against a stale diff and failed with a raw git error.
  `allow-conflicting: true` opts out.
- `scripts/check-mergeable.sh`, shared by both actions, with tests.
- `scripts/sync-base.sh`, `scripts/resolve-stale.py` and the `help` action,
  with tests.

### Changed

- `setup-command` now runs after the base sync, so migrations and dependency
  installs see the same tree as the agent.

## [0.1.5] - 2026-12-09

### Added

- The release assets include the `.intoto.jsonl` SLSA provenance statement, so
  Scorecard's Signed-Releases check can award full credit.

## [0.1.4] - 2026-12-09

### Added

- Signed release workflow: source archive, provenance attestation, cosign
  `.sigstore` bundle, and verification commands.
- Trigger phrases are matched on word boundaries, so `doc review` no longer
  starts a review.
- A dogfood caller for this repository itself.

### Changed

- Callers set `permissions: {}` at the top level and grant only job-level
  permissions.
- Examples pin `@v0.1.4`.

### Fixed

- The PHP and Laravel gate examples default to `pre-commit`, accept
  `origin/<branch>`, fail closed in CI, and run full phpstan in final mode.
- The contract documents that the fix action checks out the PR head itself.

## [0.1.3] - 2026-12-09

### Added

- OpenSSF Scorecard and zizmor workflows, a Scorecard badge, and a repo
  posture page.
- actionlint now checks the repository workflows as well as the examples.
- A test job for the prompt renderer.

### Changed

- Shell steps in the composite actions receive their inputs through `env`
  instead of inline template expansion.
- Examples pin `@v0.1.3`.

## [0.1.2] - 2026-12-09

### Added

- Laravel + Go example and recipe (PHP/phpstan/phpunit plus gofmt/vet/test).

### Changed

- `examples/php` and `docs/recipes/php.md` are now `laravel-php`, matching
  `laravel-rust` and `laravel-go`.
- All examples pin `@v0.1.2`.

## [0.1.1] - 2026-12-09

### Changed

- `oc review` is the primary review trigger; `oc run` remains an alias.
- The README, docs site and examples mention OpenCode in the tagline and use
  `oc review` in the quick start.
- Examples for Ruby on Rails, Django, FastAPI, TypeScript, Vite and a Laravel +
  Rust hybrid.

## [0.1.0] - 2026-12-09

### Added

- `review` composite action for `oc run`: access check, reaction, `oc review`
  check, shared prompt, policy file, inline findings and linked summary.
- `fix` composite action for `oc fix`: PR branch checkout, optional setup
  command, pre-commit gate, workflow-edit guard, per-thread commit/reply/resolve
  and `oc fix` check.
- Examples for Rust, PHP/Laravel, JavaScript, React, Nuxt, Next.js and Python.
- Contract, architecture, security, operations, migration and FAQ docs.
- CI for actionlint, shellcheck and YAML.
