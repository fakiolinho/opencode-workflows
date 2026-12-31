import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "render-prompt.py"


class RenderPromptTest(unittest.TestCase):
    def render(self, mode, *, policy=None, extra="", gate="scripts/opencode-gate.sh"):
        env = os.environ.copy()
        env["EXTRA_PROMPT"] = extra
        env["GATE_SCRIPT"] = gate
        args = [sys.executable, str(SCRIPT), mode, "7", "owner/repo", "8"]
        if policy is not None:
            args.append(str(policy))
        return subprocess.run(
            args,
            capture_output=True,
            text=True,
            env=env,
            check=True,
        ).stdout

    def test_review_replaces_every_placeholder(self):
        with tempfile.TemporaryDirectory() as tmp:
            policy = Path(tmp) / "policy.md"
            policy.write_text("Use tests.\n", encoding="utf-8")
            out = self.render("review", policy=policy, extra="Extra rule.")

        self.assertNotIn("{{", out)
        self.assertIn("pull request #7", out)
        self.assertIn("owner/repo", out)
        self.assertIn("Use tests.", out)
        self.assertIn("Extra rule.", out)

    def test_fix_only_invokes_the_configured_gate_directly_in_final_mode(self):
        out = self.render("fix", gate="scripts/custom-gate.sh")

        self.assertNotIn("{{", out)
        self.assertNotIn("OPENCODE_GATE_MODE=pre-commit", out)
        self.assertIn('OPENCODE_GATE_MODE=final bash "scripts/custom-gate.sh"', out)

    def test_missing_policy_is_not_an_error(self):
        out = self.render("review", policy=Path("/nonexistent/policy.md"))

        self.assertNotIn("{{", out)
        self.assertFalse(out.endswith("\n\n"))


if __name__ == "__main__":
    unittest.main()
