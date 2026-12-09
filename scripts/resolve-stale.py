#!/usr/bin/env python3
"""Resolve bot-authored review threads that no longer need a human.

A thread is stale when it is unresolved, started by this action's bot, has no
human replies, and either:

  * is outdated (the commented line no longer exists), or
  * is an older duplicate of a newer thread with the same path and finding.

Usage: resolve-stale.py <pr> [--repo owner/name] [--dry-run]
"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from collections import defaultdict
from typing import Any

BOT_LOGINS = {
    "github-actions",
    "github-actions[bot]",
    "opencode-workflows",
    "opencode-workflows[bot]",
}

QUERY = """
query($owner: String!, $name: String!, $pr: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        nodes {
          id
          isResolved
          isOutdated
          path
          line
          comments(first: 100) {
            nodes { author { login } createdAt body }
          }
        }
      }
    }
  }
}
"""

RESOLVE = """
mutation($id: ID!) {
  resolveReviewThread(input: {threadId: $id}) {
    thread { isResolved }
  }
}
"""


def gh(args: list[str]) -> str:
    result = subprocess.run(
        ["gh", *args],
        check=True,
        text=True,
        capture_output=True,
    )
    return result.stdout


def fetch_threads(pr: int, repo: str) -> list[dict[str, Any]]:
    owner, name = repo.split("/", 1)
    output = gh(
        [
            "api",
            "graphql",
            "-f",
            f"query={QUERY}",
            "-f",
            f"owner={owner}",
            "-f",
            f"name={name}",
            "-F",
            f"pr={pr}",
        ]
    )
    data = json.loads(output)
    return data["data"]["repository"]["pullRequest"]["reviewThreads"]["nodes"]


def first_comment(thread: dict[str, Any]) -> dict[str, Any]:
    comments = thread.get("comments", {}).get("nodes") or []
    return comments[0] if comments else {}


def is_bot(login: str | None) -> bool:
    return (login or "") in BOT_LOGINS


def has_human_reply(thread: dict[str, Any]) -> bool:
    comments = thread.get("comments", {}).get("nodes") or []
    return any(not is_bot((c.get("author") or {}).get("login")) for c in comments[1:])


def stale_threads(threads: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Return the threads to resolve, newest duplicate kept."""
    candidates = [
        thread
        for thread in threads
        if not thread.get("isResolved")
        and is_bot((first_comment(thread).get("author") or {}).get("login"))
        and not has_human_reply(thread)
    ]

    groups: dict[tuple[str, str], list[dict[str, Any]]] = defaultdict(list)
    for thread in candidates:
        comment = first_comment(thread)
        key = (thread.get("path") or "", comment.get("body") or "")
        groups[key].append(thread)

    stale: list[dict[str, Any]] = []
    for group in groups.values():
        group.sort(key=lambda t: first_comment(t).get("createdAt") or "")
        stale.extend(group[:-1])
        if group[-1].get("isOutdated"):
            stale.append(group[-1])
    return stale


def resolve(thread_id: str) -> None:
    gh(["api", "graphql", "-f", f"query={RESOLVE}", "-f", f"id={thread_id}"])


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("pr", type=int)
    parser.add_argument("--repo", default=os.environ.get("GITHUB_REPOSITORY", ""))
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if "/" not in args.repo:
        parser.error("--repo or GITHUB_REPOSITORY must be owner/name")

    try:
        stale = stale_threads(fetch_threads(args.pr, args.repo))
    except (subprocess.CalledProcessError, KeyError, TypeError) as error:
        print(f"::error::could not read review threads: {error}", file=sys.stderr)
        return 1

    if not stale:
        print("::notice::No stale bot review threads.")
        return 0

    for thread in stale:
        reason = "outdated" if thread.get("isOutdated") else "superseded by a newer duplicate"
        where = thread.get("path") or "?"
        if thread.get("line"):
            where += f":{thread['line']}"
        if args.dry_run:
            print(f"would resolve {thread['id']} ({where}, {reason})")
            continue
        try:
            resolve(thread["id"])
        except subprocess.CalledProcessError as error:
            # Already resolved by the agent or a maintainer is fine.
            print(f"::warning::could not resolve {thread['id']}: {error}")
            continue
        print(f"resolved {thread['id']} ({where}, {reason})")

    if not args.dry_run:
        print(f"::notice::Resolved {len(stale)} stale bot review thread(s).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
