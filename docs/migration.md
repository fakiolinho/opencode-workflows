# Migration

If a repository already has a copied `opencode-review.yml`:

1. Keep the `on`, `concurrency` and permissions blocks.
2. Replace the two jobs’ bodies with the `review`/`fix` actions.
3. Keep the services and toolchain setup in the `fix` job.
4. Move the old pre-commit gate into `scripts/opencode-gate.sh`.
5. Move the repo-specific prompt rules into `.github/opencode-policy.md`.
6. Remove the copied check-run, reaction, thread-resolution and gate shell.
7. Test `oc review` (or the `oc run` alias) on a small PR, then `oc fix`.

The caller should end up around 40–70 lines. If it is longer, the extra logic
belongs in the gate script or the policy file, not in the workflow.
