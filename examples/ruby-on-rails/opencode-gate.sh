#!/usr/bin/env bash
# Rails gate. Adapt RSpec/Minitest and services to the repository.
set -euo pipefail

bundle exec rubocop
bundle exec rails test
