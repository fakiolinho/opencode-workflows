# JavaScript

Copy [`examples/javascript/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/javascript/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Node from `.nvmrc` and runs `npm ci` after the PR branch
checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm test -- --runInBand
npm run build
```

Adapt the script names to the repository. If the repo uses Yarn or pnpm, change
`setup-command` and the gate commands together.

Policy ideas:

- keep accessibility and existing component patterns
- tests for behaviour changes
- no lockfile churn unless dependencies change
