# Contributing

1. Keep the OpenCode CLI pinned in `scripts/opencode-version` and its installer pinned by commit SHA.
2. Keep repo-specific policy out of the actions; use the policy file and gate
   script.
3. Run `actionlint`, `shellcheck` and `python3 -m py_compile` locally.
4. Update the docs and examples when an input or contract changes.
5. Do not add secrets, private URLs or company-specific rules to this public
   repository.
