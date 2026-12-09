# Changelog

## [Unreleased]

### Added

- OpenSSF Scorecard and zizmor workflows, a Scorecard badge, and a repo
  posture page.
- actionlint now checks the repository workflows as well as the examples.
- `oc fix` can submit an approving review with `approve: true` after a
  successful fix; the default token's approval may not count toward required
  approvals.

### Changed

- Shell steps in the composite actions receive their inputs through `env`
  instead of inline template expansion.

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
