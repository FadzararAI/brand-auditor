"""CLI entry point (scaffold)."""

from __future__ import annotations

import argparse
import json

from socfeed import profile_posts
from socmeta import extract


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="brand-auditor",
        description="Brand auditor scaffold on socmeta / socfeed.",
    )
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_profile = sub.add_parser("profile", help="List recent posts from a profile URL")
    p_profile.add_argument("url")
    p_profile.add_argument("--limit", type=int, default=12)

    p_post = sub.add_parser("post", help="Extract metrics from a post URL")
    p_post.add_argument("url")

    args = parser.parse_args(argv)

    if args.cmd == "profile":
        print(json.dumps(profile_posts(args.url, limit=args.limit), indent=2, default=str))
        return 0

    if args.cmd == "post":
        print(json.dumps(extract(args.url), indent=2, default=str))
        return 0

    return 1


if __name__ == "__main__":
    raise SystemExit(main())
