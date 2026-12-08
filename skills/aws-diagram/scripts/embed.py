#!/usr/bin/env python3
"""Inline bundled icons into an SVG, producing a portable standalone file.

In your draft SVG, reference icons from the bundle with the `bundle:` scheme:

    <image href="bundle:service/AWS-Lambda"  x="200" y="200" width="56" height="56"/>
    <image href="bundle:group/AWS-Cloud_32"  x="30"  y="30"  width="26" height="26"/>
    <image href="bundle:agentcore-dark/Runtime" x="80" y="80" width="52" height="52"/>

Then:  python scripts/embed.py draft.svg final.svg
       python scripts/embed.py draft.svg final.svg --bold 2

Each bundle: ref is replaced with a data: URI pulled from assets/icons.json,
so the final SVG renders anywhere with no external files. Refs that don't
resolve are reported and left as-is.

--bold N (1 to 4, default 1) multiplies the line width of pictograms and
concept icons, which are thin line drawings made for a slide. An official AWS
icon is embedded as it is.
"""
import base64
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUNDLE = json.loads((ROOT / "assets" / "icons.json").read_text(encoding="utf-8"))
SETS = BUNDLE["sets"]

REF_RE = re.compile(r'(?:xlink:)?href\s*=\s*"bundle:([^"]+)"')
LINE_SETS = ("pictogram", "pictogram-dark", "concept", "concept-dark")   # line drawings: --bold thickens them
STROKE_WIDTH = re.compile(r'(stroke-width\s*[:=]\s*"?\s*)(\d*\.?\d+)')
BOLD_MAX = 4.0


def data_uri(setname: str, name: str, bold: float = 1.0):
    entry = SETS.get(setname, {}).get(name)
    if entry is None:
        return None
    if entry["type"] == "svg":
        data = entry["data"]
        if bold != 1 and setname in LINE_SETS:
            data = STROKE_WIDTH.sub(lambda m: m.group(1) + f"{float(m.group(2)) * bold:g}", data)
        b64 = base64.b64encode(data.encode("utf-8")).decode("ascii")
        return f"data:image/svg+xml;base64,{b64}"
    return f"data:image/png;base64,{entry['data']}"


def main():
    args, bold = sys.argv[1:], 1.0
    if "--bold" in args:
        i = args.index("--bold")
        try:
            bold = float(args[i + 1])
        except (IndexError, ValueError):
            bold = 0.0
        if not 1.0 <= bold <= BOLD_MAX:
            sys.exit(f"--bold takes a value from 1 to {BOLD_MAX:g}")
        del args[i:i + 2]
    if len(args) != 2:
        print(__doc__)
        sys.exit(1)
    src, dst = Path(args[0]), Path(args[1])
    svg = src.read_text(encoding="utf-8")
    missing, embedded = [], 0

    def repl(m):
        nonlocal embedded
        ref = m.group(1)
        setname, _, name = ref.partition("/")
        uri = data_uri(setname, name, bold)
        if uri is None:
            missing.append(ref)
            return m.group(0)
        embedded += 1
        return m.group(0).replace(f"bundle:{ref}", uri)

    out = REF_RE.sub(repl, svg)
    dst.write_text(out, encoding="utf-8")
    print(f"Embedded {embedded} icon(s) -> {dst}")
    if missing:
        print("MISSING (fix these refs — check names with find_icon.py):")
        for r in missing:
            print(f"  bundle:{r}")


if __name__ == "__main__":
    main()
