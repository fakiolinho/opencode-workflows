# opencode-workflows

**Reusable OpenCode `oc review`, `oc fix` and `oc help` GitHub Actions for every repo we ship.**

<div class="hero" markdown>
A shared harness around [`anomalyco/opencode/github`](https://github.com/anomalyco/opencode/tree/latest/github).
The engine stays upstream; the policy, gates, checks and thread handling live here.
`oc run` is accepted as an alias for `oc review`.
</div>

[Get started](contract.md){ .md-button .md-button--primary }
[Architecture](architecture.md){ .md-button }

## What it gives you

<div class="grid cards" markdown>

-   **`oc review`**
    ---
    Diff-only review, inline findings, an `oc review` check and a linked summary.

-   **`oc fix`**
    ---
    Base sync, thread-by-thread fixes, a pre-commit gate, commit/reply/resolve, stale bot-thread cleanup and an `oc fix` check.

-   **`oc help`**
    ---
    One updatable comment with the commands and options, without an OpenRouter key.

-   **Repo policy**
    ---
    `.github/opencode-policy.md` carries the rules that matter for each repository.

-   **Repo gate**
    ---
    `scripts/opencode-gate.sh` decides what “passing” means: cargo, phpstan, npm, pytest, mkdocs.

-   **Thin callers**
    ---
    Services, toolchain and timeouts stay in the repo; the common loop stays here.

-   **Workflow guard**
    ---
    `.github/workflows/**` stays with the maintainer; the token cannot push it.

</div>

## Three layers

```text
anomalyco/opencode/github@<sha>   engine
            ↑
fakiolinho/opencode-workflows    harness
            ↑
your repo                        policy + gate
```

## Quick start

```yaml
- uses: fakiolinho/opencode-workflows/review@v0.2.0
  with:
    openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}
    policy-file: .github/opencode-policy.md
```

```yaml
- uses: fakiolinho/opencode-workflows/fix@v0.2.0
  with:
    openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}
    gate-script: scripts/opencode-gate.sh
    setup-command: npm ci
    policy-file: .github/opencode-policy.md
```

```yaml
- uses: fakiolinho/opencode-workflows/help@v0.2.0
```

`oc help` runs from a separate workflow, so it never cancels a review or fix.

Copy a full caller from [the examples](https://github.com/fakiolinho/opencode-workflows/tree/main/examples)
for Rust, Laravel/PHP, JavaScript, TypeScript, Vite, React, Nuxt, Next.js, Python, Ruby, Django, FastAPI, Laravel + Rust or Laravel + Go.

## Supported stacks

| Stack | Example | Gate |
| --- | --- | --- |
| Rust | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/rust) | fmt, clippy, tests, mdBook |
| Laravel / PHP | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/laravel-php) | php -l, phpstan, phpunit |
| Ruby on Rails | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/ruby-on-rails) | rubocop, rails test |
| Django | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/django) | ruff, migrations, manage.py test |
| FastAPI | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/fastapi) | ruff, pytest |
| Laravel + Rust | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/laravel-rust) | phpstan/phpunit + cargo |
| Laravel + Go | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/laravel-go) | phpstan/phpunit + gofmt/vet/test |
| JavaScript | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/javascript) | lint, test, build |
| TypeScript | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/typescript) | lint, typecheck, test, build |
| Vite | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/vite) | lint, typecheck, test, build |
| React | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/react) | lint, test, build |
| Nuxt | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/nuxt) | lint, test, build |
| Next.js | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/nextjs) | lint, test, build |
| Python | [example](https://github.com/fakiolinho/opencode-workflows/tree/main/examples/python) | ruff, pytest |

## Next

- [Contract](contract.md): inputs, permissions, gate and policy.
- [Security](security.md): tokens, forks, prompt injection and pinning.
- [Operations](operations.md): rollout, upgrades and troubleshooting.
