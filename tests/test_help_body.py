import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class HelpBodyTest(unittest.TestCase):
    def test_help_body_lists_commands_and_options(self):
        body = (ROOT / "help" / "help.md").read_text(encoding="utf-8")
        self.assertTrue(body.startswith("<!-- oc-help -->"))
        for text in (
            "`oc review`",
            "`oc run`",
            "`oc fix`",
            "`oc help`",
            "`update`",
            "`resolve-stale`",
            "`allow-conflicting`",
            "write access",
        ):
            self.assertIn(text, body)

    def test_help_example_is_a_separate_workflow(self):
        workflow = (ROOT / "examples" / "opencode-help.yml").read_text(
            encoding="utf-8"
        )
        self.assertIn("oc help", workflow)
        self.assertIn("opencode-workflows/help@", workflow)
        self.assertIn("permissions: {}", workflow)

    def test_fix_action_syncs_and_resolves(self):
        action = (ROOT / "fix" / "action.yml").read_text(encoding="utf-8")
        self.assertIn("sync-base.sh", action)
        self.assertIn("resolve-stale.py", action)
        self.assertIn("resolve-stale:", action)
        self.assertIn("update:", action)


if __name__ == "__main__":
    unittest.main()
