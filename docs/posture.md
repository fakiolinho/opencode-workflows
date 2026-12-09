# Repo posture

The repository is checked by three tools, on every push to `main`, on pull
requests where it makes sense, and on a schedule.

| Tool | What it checks |
| --- | --- |
| [OpenSSF Scorecard](https://github.com/ossf/scorecard) | branch protection, code review, pinned dependencies, token permissions, dangerous workflows, signed releases, SAST, security policy, dependency updates, known vulnerabilities |
| [zizmor](https://docs.zizmor.sh) | GitHub Actions security: template injection, excessive permissions, unpinned actions, cache poisoning, `pull_request_target` misuse |
| [actionlint](https://github.com/rhysd/actionlint) | workflow syntax, expressions, and shellcheck on `run:` blocks |

The Scorecard badge in the README is the public summary:

[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/fakiolinho/opencode-workflows/badge)](https://scorecard.dev/viewer/?uri=github.com/fakiolinho/opencode-workflows)

## Where the results are

- **Scorecard**: the badge, the [Scorecard viewer](https://scorecard.dev/viewer/?uri=github.com/fakiolinho/opencode-workflows), and the Security → Code scanning alerts tab.
- **zizmor**: Security → Code scanning alerts, from the SARIF upload.
- **actionlint**: the `ci` workflow log.

## Run them locally

```sh
uvx zizmor .
go install github.com/rhysd/actionlint/cmd/actionlint@v1.7.12
"$(go env GOPATH)/bin/actionlint" .github/workflows/*.yml examples/*/opencode-review.yml
```

## What it proves

The controls are present and observable: actions are pinned by commit SHA, the
token permissions are scoped to the job, workflows do not interpolate untrusted
data into shell commands, dependencies are pinned, and the repository has a
security policy and CI.

## What it does not prove

A high Scorecard score is not a guarantee. It says the expected controls are in
place, not that the code is free of vulnerabilities. Branch protection, required
reviews and signed releases are repository settings; Scorecard reports them but
cannot enforce them. zizmor and actionlint find classes of mistakes, not every
mistake.

Treat the score as a floor and the alerts as work to do, not as a certificate.
