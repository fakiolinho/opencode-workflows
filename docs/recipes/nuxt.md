# Nuxt

Copy [`examples/nuxt/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/nuxt/opencode-review.yml) to
`.github/workflows/opencode-review.yml`.

The fix job installs Node and runs `npm ci` after the PR checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm run test
npm run build
```

Adapt to the repo’s Nuxt scripts (`nuxi build`, Vitest, etc.).

Policy ideas:

- keep server routes and composables in their existing layers
- tests for behaviour changes
- no generated `.nuxt` or `.output` files
