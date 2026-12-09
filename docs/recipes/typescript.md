# TypeScript

Copy [`examples/typescript/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/typescript/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

This is for a TypeScript library, CLI or service built with `tsc`. The fix job
installs Node from `.nvmrc` and runs `npm ci` after the PR checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm run typecheck
npm test -- --runInBand
npm run build
```

Add a `typecheck` script that runs `tsc --noEmit` (or `tsc -p tsconfig.build.json
--noEmit`) if the repo does not have one. For a Jest project, `--runInBand`
avoids worker flakiness in CI; for Vitest, use `--run`.

Policy ideas:

- no `any` without a reason
- exported types need to stay backwards compatible
- tests for behaviour changes
- no build output in the diff
