import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "resolve_stale", ROOT / "scripts" / "resolve-stale.py"
)
assert SPEC and SPEC.loader
resolve_stale = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(resolve_stale)


def comment(author="github-actions", body="finding", created="2026-01-01T00:00:00Z"):
    return {
        "author": {"login": author},
        "body": body,
        "createdAt": created,
    }


def thread(
    thread_id,
    *,
    body="finding",
    path="src/lib.rs",
    line=10,
    created="2026-01-01T00:00:00Z",
    outdated=False,
    resolved=False,
    comments=None,
):
    return {
        "id": thread_id,
        "isResolved": resolved,
        "isOutdated": outdated,
        "path": path,
        "line": line,
        "comments": {"nodes": comments or [comment(body=body, created=created)]},
    }


class StaleThreadsTest(unittest.TestCase):
    def test_outdated_bot_thread_is_stale(self):
        found = resolve_stale.stale_threads([thread("a", outdated=True)])
        self.assertEqual([t["id"] for t in found], ["a"])

    def test_thread_with_a_human_reply_is_left_open(self):
        t = thread(
            "a",
            outdated=True,
            comments=[
                comment(),
                comment(author="maintainer", body="still true"),
            ],
        )
        self.assertEqual(resolve_stale.stale_threads([t]), [])

    def test_older_duplicate_is_resolved_and_newest_kept(self):
        old = thread("old", created="2026-01-01T00:00:00Z")
        new = thread("new", created="2026-01-02T00:00:00Z")
        found = resolve_stale.stale_threads([old, new])
        self.assertEqual([t["id"] for t in found], ["old"])

    def test_newest_duplicate_is_resolved_when_outdated(self):
        old = thread("old", created="2026-01-01T00:00:00Z")
        new = thread("new", created="2026-01-02T00:00:00Z", outdated=True)
        found = resolve_stale.stale_threads([old, new])
        self.assertEqual({t["id"] for t in found}, {"old", "new"})

    def test_human_and_resolved_threads_are_ignored(self):
        human = thread(
            "human",
            outdated=True,
            comments=[comment(author="maintainer")],
        )
        resolved = thread("resolved", outdated=True, resolved=True)
        self.assertEqual(resolve_stale.stale_threads([human, resolved]), [])

    def test_different_findings_are_not_collapsed(self):
        one = thread("one", body="first finding")
        two = thread("two", body="second finding")
        self.assertEqual(resolve_stale.stale_threads([one, two]), [])


if __name__ == "__main__":
    unittest.main()
