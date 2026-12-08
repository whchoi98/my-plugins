#!/usr/bin/env python3
"""Find icons in the bundled assets/icons.json.

Usage:
  python scripts/find_icon.py ec2
  python scripts/find_icon.py "api gateway" lambda s3      # multiple at once
  python scripts/find_icon.py --set pictogram,concept user cost   # only these sets
  python scripts/find_icon.py --list service               # list a whole set

Prints ranked matches as `set/name`. Icons live inside assets/icons.json
(one file, not hundreds), so reference them by `set/name` and let embed.py
pull the actual SVG/PNG out when you build a diagram. Fuzzy, case/hyphen-
insensitive, with common AWS abbreviation aliases.

An AWS service is found in `service` (and its parts in `resource`). A subject
that is not a service (a person, a device, data, security, cost, an industry)
is found with `--set pictogram,concept`.

A search without `--set` lists the official AWS icons first, whatever the
score, and pictograms and concept icons after them: a service that also has a
pictogram (`pictogram/sns`) is still found as `service/...` first.

`pictogram-dark` and `concept-dark` hold the same names as `pictogram` and
`concept`, drawn in white for a dark background. A search without `--set`
leaves them out; name them in `--set` or with `--list` to see them.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUNDLE = json.loads((ROOT / "assets" / "icons.json").read_text(encoding="utf-8"))
SETS = BUNDLE["sets"]
DARK_TWINS = ("pictogram-dark", "concept-dark")   # white twins of pictogram and concept: same names
LINE_SETS = ("pictogram", "concept") + DARK_TWINS  # not official AWS Architecture Icons: listed after them

ALIASES = {
    "alb": "elastic load balancing", "nlb": "elastic load balancing",
    "elb": "elastic load balancing", "load balancer": "elastic load balancing",
    "ecs": "elastic container service", "ecr": "elastic container registry",
    "eks": "elastic kubernetes service", "s3": "simple storage service",
    "sqs": "simple queue service", "sns": "simple notification service",
    "ses": "simple email service", "rds": "relational database service",
    "vpc": "virtual private cloud", "ddb": "dynamodb", "apigw": "api gateway",
    "asg": "ec2 auto scaling", "iam": "identity and access management",
    "kms": "key management service", "efs": "elastic file system",
    "ebs": "elastic block store", "msk": "managed streaming for apache kafka",
    "sfn": "step functions", "step functions": "step functions",
}


def norm(s: str) -> str:
    return "".join(c for c in s.lower() if c.isalnum())


def score(query: str, name: str) -> int:
    q, n = norm(query), norm(name)
    if q == n:
        return 100
    if n.endswith(q) or n.startswith(q):
        return 80
    if q in n:
        return 60
    qt = set(query.lower().replace("-", " ").split())
    nt = set(name.lower().replace("-", " ").replace("_", " ").split())
    if qt & nt:
        return 30 + 5 * len(qt & nt)
    return 0


def search(query: str, k: int = 5, sets=None):
    """Up to k (score, 'set/name') hits and the number of matches left out."""
    ql = query.lower().strip()
    queries = [query] + ([ALIASES[ql]] if ql in ALIASES else [])
    names = sets if sets else [s for s in SETS if s not in DARK_TWINS]
    results = []
    for setname in names:
        for name in SETS[setname]:
            s = max(score(q, name) for q in queries)
            if s > 0:
                results.append((s, f"{setname}/{name}"))
    if sets:
        results.sort(key=lambda r: -r[0])
    else:   # official icons first: a pictogram never outranks the icon of a service
        results.sort(key=lambda r: (r[1].split("/", 1)[0] in LINE_SETS, -r[0]))
    return results[:k], max(0, len(results) - k)


def set_list() -> str:
    return ", ".join(f"{k} ({len(v)})" for k, v in SETS.items())


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        print("Available sets:", set_list())
        sys.exit(1)
    if args[0] == "--list":
        setname = args[1] if len(args) > 1 else "service"
        for name in sorted(SETS.get(setname, {})):
            print(f"{setname}/{name}")
        return
    sets = None
    if args[0] == "--set":
        if len(args) < 3:
            sys.exit("usage: find_icon.py --set <set>[,<set>...] <keyword> [<keyword> ...]")
        sets = [s for s in args[1].split(",") if s]
        unknown = [s for s in sets if s not in SETS]
        if unknown or not sets:
            print("no such set: " + ", ".join(unknown), file=sys.stderr)
            print("Available sets: " + set_list(), file=sys.stderr)
            sys.exit(2)
        args = args[2:]
    for query in args:
        print(f"# {query}")
        hits, more = search(query, sets=sets)
        if not hits:
            where = "--list " + sets[0] if sets else "--list service"
            print(f"  (no match — try: python scripts/find_icon.py {where})")
        for s, ref in hits:
            print(f"  [{s:3}] {ref}")
        if more:
            print(f"  (+{more} more — narrow the keyword" + ("" if sets else " or search one set with --set <set>[,<set>...]") + ")")
        print()


if __name__ == "__main__":
    main()
