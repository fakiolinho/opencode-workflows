# Laravel / PHP

Copy [`examples/laravel-php/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/laravel-php/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job defines the Postgres/pgvector and Redis services and installs PHP 8.3.
The action checks out the PR branch first, then runs:

```yaml
setup-command: |
  PGPASSWORD=password psql -h 127.0.0.1 -U sail -d search_service -c "CREATE EXTENSION IF NOT EXISTS vector"
  composer install -q --no-ansi --no-interaction --no-scripts --no-progress --prefer-dist
  php artisan migrate --force
```

`scripts/opencode-gate.sh`:

```sh
php -l <changed files>
vendor/bin/phpstan analyse --no-progress --memory-limit=2G <changed files>
vendor/bin/phpunit <changed tests>
```

Use `OPENCODE_GATE_MODE` to choose staged files for pre-commit and the PR scope
for the final gate.

For a Laravel app with a Rust or Go service in the same repository, see the
[Laravel + Rust](laravel-rust.md) and [Laravel + Go](laravel-go.md) recipes.

Policy ideas:

- logic in `app/Services`, not controllers
- a behaviour change needs a test
- customer-facing text must not name internal engines
