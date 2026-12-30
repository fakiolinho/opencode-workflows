import pathlib
import re
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class ActionsTest(unittest.TestCase):
    def test_version_and_installer_are_pinned(self):
        version = (ROOT / "scripts" / "opencode-version").read_text(encoding="utf-8").strip()
        self.assertRegex(version, r"^1\.\d+\.\d+$")
        installer = (ROOT / "scripts" / "install-opencode.sh").read_text(encoding="utf-8")
        self.assertRegex(installer, r"installer_ref=[0-9a-f]{40}")
        self.assertIn('--version "$version"', installer)
        self.assertIn("--no-modify-path", installer)

    def test_actions_share_the_pinned_cli_and_platform_cache_key(self):
        for name in ("review/action.yml", "fix/action.yml"):
            action = (ROOT / name).read_text(encoding="utf-8")
            self.assertIn("opencode-version", action, name)
            self.assertIn("opencode-platform.sh", action, name)
            self.assertIn("steps.cli.outputs.platform", action, name)
            self.assertIn('exec "$cli" github run', action, name)
            self.assertIn('USE_GITHUB_TOKEN: "true"', action, name)

    def test_platform_script_emits_a_variant_token(self):
        out = subprocess.check_output(
            ["bash", str(ROOT / "scripts" / "opencode-platform.sh")], text=True
        ).strip()
        self.assertRegex(out, r"^[a-z0-9]+-[a-z0-9_]+-[a-z]+-(default|baseline)$")


if __name__ == "__main__":
    unittest.main()
