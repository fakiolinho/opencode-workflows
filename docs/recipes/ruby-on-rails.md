# Ruby on Rails

Copy [`examples/ruby-on-rails/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/ruby-on-rails/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Ruby 3.3 and runs `bundle install` after the PR checkout.

`scripts/opencode-gate.sh`:

```sh
bundle exec rubocop
bundle exec rails test
```

For RSpec, use `bundle exec rspec`. If the app needs Postgres or Redis, add the
services to the fix job and run `bin/rails db:prepare` in `setup-command`.

Policy ideas:

- keep logic in models/services, not controllers
- tests for behaviour changes
- no schema changes without a migration
