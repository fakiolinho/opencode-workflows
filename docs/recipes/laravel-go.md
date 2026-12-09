# Laravel + Go

Copy [`examples/laravel-go/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/laravel-go/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

This is for a Laravel/PHP app with a Go service or CLI in the same repository.
The fix job installs PHP 8.3 and Go from `go.mod`, then runs:

```yaml
setup-command: |
  composer install -q --no-ansi --no-interaction --no-scripts --no-progress --prefer-dist
  go mod download
```

`scripts/opencode-gate.sh` runs both sides:

```sh
php -l <changed files>
vendor/bin/phpstan analyse --no-progress --memory-limit=2G <changed files>
vendor/bin/phpunit <changed tests>

gofmt -l .
go vet ./...
go test ./...
```

Add Postgres/Redis services and `php artisan migrate --force` if the Laravel
side needs them, as in the [Laravel/PHP recipe](laravel-php.md).

Policy ideas:

- keep the PHP and Go boundaries explicit
- tests for behaviour changes on both sides
- no generated binaries or `vendor/` in the diff
- no workflow edits
