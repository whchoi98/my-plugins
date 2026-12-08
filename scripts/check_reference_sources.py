#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tell whether the sources a skill follows by hand have moved since they were last read.

Usage: python3 scripts/check_reference_sources.py [--skill NAME] [--file PATH]

Reads scripts/reference-sources.json. For each source that is a repository it asks the remote for the
commit of `ref` (git ls-remote, nothing is cloned and no code of the source runs) and compares it with
`reviewed`. A source that is a page has no commit: it is listed as one to read by hand.

Exit 0: every repository is at the commit that was reviewed. Exit 10: at least one moved (the same code
`sync_upstream_skills.py check` uses for "update available"). Exit 2: the file is wrong or a remote
could not be read.

A skill is updated together with its sources: run this and `sync_upstream_skills.py check` first, read
what changed in the files the entry names, bring over what applies, then set `reviewed` and
`reviewed_on` (docs/runbooks/sync-upstream-skills.md, section 8).
"""
import argparse
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT = os.path.join(HERE, "reference-sources.json")
REPO_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*/[A-Za-z0-9._-]+$")
SHA_RE = re.compile(r"^[0-9a-f]{7,40}$")
REF_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._/-]*$")   # never an option of git: no leading dash
MOVED = 10


def load(path):
    with open(path, encoding="utf-8") as fh:
        data = json.load(fh)
    sources = data.get("sources")
    if data.get("schema") != 1 or not isinstance(sources, list) or not sources:
        raise ValueError("expected schema 1 and a non-empty list of sources")
    for src in sources:
        for key in ("skill", "name", "reviewed_on", "into"):
            if not src.get(key):
                raise ValueError("%s: no %s" % (src.get("name", "?"), key))
        if ("repo" in src) == ("page" in src):
            raise ValueError("%s: give either repo or page" % src["name"])
        if "repo" in src:
            if not REPO_RE.match(src["repo"]):
                raise ValueError("%s: repo is not owner/name" % src["name"])
            if not SHA_RE.match(src.get("reviewed", "")):
                raise ValueError("%s: reviewed is not a commit" % src["name"])
            if not REF_RE.match(src.get("ref", "HEAD")):
                raise ValueError("%s: ref is not a branch or tag name" % src["name"])
        elif not src["page"].startswith("https://"):
            raise ValueError("%s: page is not an https address" % src["name"])
    return sources


def url_of(src):
    # REFERENCE_SOURCES_BASE lets the tests point at local repositories instead of github.com
    base = os.environ.get("REFERENCE_SOURCES_BASE", "https://github.com").rstrip("/")
    return "%s/%s" % (base, src["repo"])


def remote_head(src):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0")
    env.pop("GIT_ASKPASS", None)
    done = subprocess.run(["git", "ls-remote", "--", url_of(src), src.get("ref", "HEAD")],
                          env=env, capture_output=True, text=True, timeout=60)
    line = done.stdout.split("\n", 1)[0].split()
    if done.returncode != 0 or not line or not SHA_RE.match(line[0]):
        raise RuntimeError("%s: the remote could not be read" % src["repo"])
    return line[0]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--skill", help="only the sources of this skill")
    ap.add_argument("--file", default=DEFAULT, help="the list to read (default: reference-sources.json next to this script)")
    args = ap.parse_args(argv)
    try:
        sources = load(args.file)
    except (OSError, ValueError) as err:
        print("reference sources: %s" % err, file=sys.stderr)
        return 2
    if args.skill:
        sources = [s for s in sources if args.skill in [x.strip() for x in s["skill"].split(",")]]
        if not sources:
            print("no source is listed for %s" % args.skill)
            return 0
    moved = failed = 0
    for src in sources:
        head = "%s (%s)" % (src["name"], src["skill"])
        if "page" in src:
            print("READ BY HAND  %s: %s, last read %s" % (head, src["page"], src["reviewed_on"]))
            continue
        try:
            now = remote_head(src)
        except (RuntimeError, OSError, subprocess.SubprocessError) as err:
            failed += 1
            print("UNKNOWN       %s: %s" % (head, err))
            continue
        if now.startswith(src["reviewed"]) or src["reviewed"].startswith(now):
            print("CURRENT       %s: %s, reviewed %s" % (head, now[:7], src["reviewed_on"]))
            continue
        moved += 1
        print("MOVED         %s: %s -> %s" % (head, src["reviewed"][:7], now[:7]))
        print("              compare: https://github.com/%s/compare/%s...%s" % (src["repo"], src["reviewed"][:7], now[:7]))
        for path in src.get("read", []):
            print("              read:    %s" % path)
        for path in src["into"]:
            print("              into:    %s" % path)
    if failed:
        return 2
    return MOVED if moved else 0


if __name__ == "__main__":
    sys.exit(main())
