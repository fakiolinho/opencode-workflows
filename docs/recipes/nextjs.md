# Next.js

Copy [`examples/nextjs/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/nextjs/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Node and runs `npm ci` after the PR checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm run test
npm run build
```

Adapt to the repo’s Next.js scripts (`next lint`, Vitest/Jest, `next build`).

Policy ideas:

- keep server/client boundaries intact
- tests for behaviour changes
- no generated `.next` files
