import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "check-mergeable.sh"

STUB = """#!/usr/bin/env bash
case "$*" in
  *"--json mergeable"*) echo "${STUB_MERGEABLE:-MERGEABLE}" ;;
  *"--json baseRefName"*) echo "main" ;;
  *"pr comment"*) printf '%s\\n' "$@" > "$STUB_COMMENT_FILE" ;;
  *) exit 0 ;;
esac
"""


class CheckMergeableTest(unittest.TestCase):
    def run_guard(self, mergeable="MERGEABLE", allow="false", command="oc fix"):
        tmp = tempfile.mkdtemp()
        bin_dir = Path(tmp) / "bin"
        bin_dir.mkdir()
        gh = bin_dir / "gh"
        gh.write_text(STUB)
        gh.chmod(0o755)

        comment = Path(tmp) / "comment.txt"
        env = dict(os.environ)
        env["PATH"] = f"{bin_dir}:{env['PATH']}"
        env["STUB_MERGEABLE"] = mergeable
        env["STUB_COMMENT_FILE"] = str(comment)

        result = subprocess.run(
            ["bash", str(SCRIPT), "42", command, allow],
            capture_output=True,
            text=True,
            env=env,
        )
        body = comment.read_text() if comment.exists() else ""
        return result.returncode, body

    def test_conflicting_pull_request_is_refused_with_an_explanation(self):
        code, body = self.run_guard("CONFLICTING")

        self.assertEqual(10, code)
        self.assertIn("conflicts with its base", body)
        self.assertIn("**oc fix** did not start", body)
        self.assertIn("no CI checks are created", body)
        self.assertIn("git fetch origin main && git rebase origin/main", body)
        self.assertIn("Comment `oc fix` again", body)

    def test_the_comment_names_the_command_that_was_refused(self):
        _, body = self.run_guard("CONFLICTING", command="oc run")

        self.assertIn("**oc run** did not start", body)
        self.assertIn("Comment `oc run` again", body)

    def test_a_mergeable_pull_request_proceeds_without_a_comment(self):
        code, body = self.run_guard("MERGEABLE")

        self.assertEqual(0, code)
        self.assertEqual("", body)

    def test_unknown_mergeability_proceeds(self):
        code, body = self.run_guard("UNKNOWN")

        self.assertEqual(0, code)
        self.assertEqual("", body)

    def test_allow_conflicting_opts_out(self):
        code, body = self.run_guard("CONFLICTING", allow="true")

        self.assertEqual(0, code)
        self.assertEqual("", body)


if __name__ == "__main__":
    unittest.main()