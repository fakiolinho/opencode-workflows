import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "check-trigger.sh"


class CheckTriggerTest(unittest.TestCase):
    def matches(self, body, mentions="oc review,oc run"):
        return (
            subprocess.run(
                ["bash", str(SCRIPT), body, mentions],
                capture_output=True,
                text=True,
            ).returncode
            == 0
        )

    def test_trigger_at_boundaries(self):
        for body in [
            "oc review",
            "please oc review",
            "oc review\nplease",
            "OC REVIEW!",
            "oc run",
        ]:
            self.assertTrue(self.matches(body), body)

    def test_substrings_do_not_trigger(self):
        for body in ["doc review", "proc review", "oc reviews", "no trigger"]:
            self.assertFalse(self.matches(body), body)

    def test_custom_mentions(self):
        self.assertTrue(self.matches("oc fix", "oc fix"))
        self.assertFalse(self.matches("oc review", "oc fix"))

    def test_regex_metacharacters_are_literal(self):
        self.assertTrue(self.matches("oc.review", "oc.review"))
        self.assertFalse(self.matches("ocXreview", "oc.review"))
        self.assertTrue(self.matches("oc+review", "oc+review"))
        self.assertFalse(self.matches("ocreview", "oc+review"))


if __name__ == "__main__":
    unittest.main()
