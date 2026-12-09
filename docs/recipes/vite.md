# Vite

Copy [`examples/vite/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/vite/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

This covers Vite apps regardless of the UI framework (React, Vue, Svelte,
Solid). The fix job installs Node from `.nvmrc` and runs `npm ci` after the PR
checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm run typecheck
npm test -- --run
npm run build
```

Vitest runs once with `--run`; if the repo uses Jest, swap in
`--watchAll=false`. `vite build` is the production build check.

Policy ideas:

- keep components small and reuse the existing patterns
- tests for behaviour changes
- no `dist/` or generated assets
- keep `vite.config.ts` changes deliberate
