#!/usr/bin/env python3
"""Render a review/fix prompt from the shared template and repo policy."""
from __future__ import annotations

import os
import sys
from pathlib import Path

mode, pr, repo, max_comments = sys.argv[1:5]
policy_path = sys.argv[5] if len(sys.argv) > 5 else ""
gate_script = os.environ.get("GATE_SCRIPT", "scripts/opencode-gate.sh")
extra_prompt = os.environ.get("EXTRA_PROMPT", "")

template = Path(__file__).with_name(f"{mode}-prompt.md").read_text()
policy = ""
if policy_path and Path(policy_path).is_file():
    policy = Path(policy_path).read_text()

text = template
owner, _, name = repo.partition("/")
for key, value in {
    "{{PR}}": pr,
    "{{REPO}}": repo,
    "{{REPO_OWNER}}": owner,
    "{{REPO_NAME}}": name,
    "{{MAX_COMMENTS}}": max_comments,
    "{{GATE_SCRIPT}}": gate_script,
    "{{POLICY}}": policy.strip(),
    "{{EXTRA}}": extra_prompt.strip(),
}.items():
    text = text.replace(key, value)

# Collapse the placeholder-only gaps when a policy/extra block is absent.
lines = [line.rstrip() for line in text.splitlines()]
while lines and not lines[-1]:
    lines.pop()
print("\n".join(lines))
