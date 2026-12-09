# React

Copy [`examples/react/opencode-review.yml`](https://github.com/fakiolinho/opencode-workflows/blob/main/examples/react/opencode-review.yml)
to `.github/workflows/opencode-review.yml`.

The fix job installs Node and runs `npm ci` after the PR checkout.

`scripts/opencode-gate.sh`:

```sh
npm run lint
npm test -- --watchAll=false
npm run build
```

For a Vite app, use the test runner’s non-watch command instead of
`--watchAll=false`.

Policy ideas:

- preserve existing component and styling patterns
- add a test for a behaviour change
- keep bundle-size checks in the gate if the repo has them
