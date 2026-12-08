#!/usr/bin/env python3
"""Add icons to the icon bundle, assets/icons.json. The bundle is read first and only added to.

Usage
  python3 build_bundle.py                    list the sets of the bundle; nothing is written
  python3 build_bundle.py --official [DIR]   add the service and resource icons of an AWS Architecture Icons release
                                             that the bundle lacks
  python3 build_bundle.py --kit DIR          write the pictogram and concept sets from an aws-icon-kit folder
  --bundle FILE   read this bundle instead of assets/icons.json
  --out FILE      write there instead of the bundle that was read

--official  DIR is the copy of the release in ../aws-diagram-design/assets/aws-icons (the default) or an unzipped
            Asset Package from https://aws.amazon.com/architecture/icons/. A service icon is Arch_<Name>_64.svg
            or, without one, Arch_<Name>_48.svg; a resource icon is Res_<Name>_48.svg or Res_<Name>_48_Light.svg.
            Only a name the set does not hold yet is added: an icon already in the bundle is never changed or
            removed, so a reference written before keeps working. "&" in a name is written "and".
--kit       DIR holds pictograms/light, pictograms/dark and concepts/<theme>/ (lower-case file names with hyphens,
            a white variant as <name>_white.svg). The four sets pictogram, pictogram-dark, concept and concept-dark
            are written anew from it and no other set is touched. A concept icon is named <theme>-<name>. Where the
            kit has only one variant of a concept icon, the other is made by swapping the line color
            (squid ink and white); accent colors stay.

Exit 0 on success, 2 when the source is missing or holds a file that is not a plain SVG (nothing is written then).
"""
import argparse
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUNDLE = ROOT / "assets" / "icons.json"
OFFICIAL = ROOT.parent / "aws-diagram-design" / "assets" / "aws-icons"

KIT_SETS = ("pictogram", "pictogram-dark", "concept", "concept-dark")
NAME = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")
SERVICE = re.compile(r"Arch_(?P<name>.+)_(?P<px>64|48)\.svg\Z")
RESOURCE = re.compile(r"Res_(?P<name>.+)_48(?:_Light)?\.svg\Z")

# What an icon file may not hold: it is shown from a data: URI, and the bundle ships to every user.
UNSAFE = re.compile(r"<script|<foreignObject|<image|<iframe|<!ENTITY|javascript:|\son[a-z]+\s*=|"
                    r"""href\s*=\s*["'](?!#)|url\(\s*["']?(?!#)""", re.I)

INK = re.compile(r"#(?:232f3e|252f3e|242e3d|232e3f|242f3e)\b", re.I)   # the squid-ink line colors of the kit
GRAY = re.compile(r"#(?:879196|869196|869095)\b", re.I)                # line color of the icons drawn in gray only
WHITE = re.compile(r"#fff(?:fff)?\b", re.I)


class SourceError(Exception):
    pass


def read_svg(path: Path) -> str:
    data = path.read_text(encoding="utf-8")
    if "<svg" not in data:
        raise SourceError(f"{path}: not an SVG")
    hit = UNSAFE.search(data)
    if hit:
        raise SourceError(f"{path}: holds {hit.group(0).strip()!r}; only plain drawing elements go into the bundle")
    return data


def entry(data: str) -> dict:
    return {"type": "svg", "data": data}


def to_dark(data: str, path: Path) -> str:
    """White-line variant of an icon drawn for a light background."""
    out, n = INK.subn("#fff", data)
    if not n:
        out, n = GRAY.subn("#fff", data)
    if not n:
        raise SourceError(f"{path}: no line color to turn white; add {path.stem}_white.svg to the kit")
    return out


def to_light(data: str, path: Path) -> str:
    """Squid-ink variant of an icon the kit has in white only."""
    out, n = WHITE.subn("#232f3e", data)
    if not n:
        raise SourceError(f"{path}: no white line to turn dark; add {path.stem.removesuffix('_white')}.svg to the kit")
    return out


def official_icons(src: Path):
    """({service name: path}, {resource name: path}) of a release folder, 64 px service files before 48 px ones."""
    service, resource = {}, {}
    for p in sorted(src.rglob("*.svg")):
        m = SERVICE.match(p.name)
        if m:
            name = m["name"].replace("&", "and")
            if name not in service or (m["px"] == "64" and "_64.svg" not in service[name].name):
                service[name] = p
            continue
        m = RESOURCE.match(p.name)
        if m and "_Dark" not in p.name:
            resource.setdefault(m["name"].replace("&", "and"), p)
    return service, resource


def add_official(sets: dict, src: Path) -> dict:
    if not src.is_dir():
        raise SourceError(f"{src}: no such folder")
    service, resource = official_icons(src)
    if not service and not resource:
        raise SourceError(f"{src}: no Arch_*_48.svg, Arch_*_64.svg or Res_*_48.svg file below it")
    added = {}
    for setname, found in (("service", service), ("resource", resource)):
        have = sets.setdefault(setname, {})
        new = {name: entry(read_svg(found[name])) for name in sorted(found) if name not in have}
        sets[setname] = dict(sorted({**have, **new}.items()))
        added[setname] = sorted(new)
    return added


def kit_sets(src: Path) -> dict:
    light, dark, concepts = src / "pictograms" / "light", src / "pictograms" / "dark", src / "concepts"
    for folder in (light, dark, concepts):
        if not folder.is_dir():
            raise SourceError(f"{folder}: no such folder; --kit takes a folder with pictograms/light, "
                              "pictograms/dark and concepts/<theme>")
    out = {name: {} for name in KIT_SETS}

    names = {v: {p.stem: p for p in sorted(folder.glob("*.svg"))} for v, folder in (("light", light), ("dark", dark))}
    odd = sorted(set(names["light"]) ^ set(names["dark"]))
    if odd:
        raise SourceError("pictograms/light and pictograms/dark hold different names: " + ", ".join(odd[:8]))
    for name, path in names["light"].items():
        if not NAME.match(name):
            raise SourceError(f"{path}: the name is lower case with hyphens")
        out["pictogram"][name] = entry(read_svg(path))
        out["pictogram-dark"][name] = entry(read_svg(names["dark"][name]))

    for theme in sorted(p for p in concepts.iterdir() if p.is_dir()):
        if not NAME.match(theme.name):
            raise SourceError(f"{theme}: the theme name is lower case with hyphens")
        files = {p.stem: p for p in sorted(theme.glob("*.svg"))}
        for stem in sorted({s.removesuffix("_white") for s in files}):
            if not NAME.match(stem):
                raise SourceError(f"{theme / stem}.svg: the name is lower case with hyphens")
            name = f"{theme.name}-{stem}"
            if name in out["concept"]:
                raise SourceError(f"{theme / stem}.svg: the name {name} is taken by another theme")
            plain, white = files.get(stem), files.get(stem + "_white")
            out["concept"][name] = entry(read_svg(plain) if plain else to_light(read_svg(white), white))
            out["concept-dark"][name] = entry(read_svg(white) if white else to_dark(read_svg(plain), plain))
    if not out["pictogram"] or not out["concept"]:
        raise SourceError(f"{src}: no pictogram or no concept icon found")
    return out


def summary(sets: dict) -> str:
    return ", ".join(f"{name} {len(icons)}" for name, icons in sets.items())


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--official", nargs="?", const=str(OFFICIAL), metavar="DIR")
    ap.add_argument("--kit", metavar="DIR")
    ap.add_argument("--bundle", default=str(BUNDLE), metavar="FILE")
    ap.add_argument("--out", metavar="FILE")
    args = ap.parse_args()

    bundle_path = Path(args.bundle)
    try:
        bundle = json.loads(bundle_path.read_text(encoding="utf-8"))
        sets = bundle["sets"]
    except (OSError, ValueError, KeyError) as exc:
        print(f"{bundle_path}: not an icon bundle ({exc})", file=sys.stderr)
        return 2
    before = {name: dict(icons) for name, icons in sets.items()}
    total = sum(len(v) for v in sets.values())

    if not args.official and not args.kit:
        for name, icons in sets.items():
            print(f"  {name}: {len(icons)}")
        print(f"{bundle_path}: {total} icons in {len(sets)} sets, {bundle_path.stat().st_size / 1e6:.2f} MB. "
              "Nothing written: pass --official or --kit to add icons.")
        return 0

    try:
        if args.official:
            added = add_official(sets, Path(args.official))
            for setname, names in added.items():
                print(f"  {setname}: +{len(names)}" + (" (" + ", ".join(names[:12]) + (", ..." if len(names) > 12 else "") + ")"
                                                      if names else ""))
        if args.kit:
            new = kit_sets(Path(args.kit))
            for setname in KIT_SETS:
                gone = sorted(set(before.get(setname, {})) - set(new[setname]))
                if gone:
                    print(f"  {setname}: {len(gone)} name(s) of the bundle are not in the kit and go away: "
                          + ", ".join(gone[:12]), file=sys.stderr)
                sets[setname] = new[setname]
                print(f"  {setname}: {len(new[setname])}")
    except SourceError as exc:
        print(f"{exc}\nNothing written.", file=sys.stderr)
        return 2

    # What the bundle held stays as it was: every set but the four the kit writes.
    for setname, icons in before.items():
        if args.kit and setname in KIT_SETS:
            continue
        for name, old in icons.items():
            if sets.get(setname, {}).get(name) != old:
                print(f"{setname}/{name} would change. Nothing written.", file=sys.stderr)
                return 2

    out = Path(args.out) if args.out else bundle_path
    tmp = out.with_name(out.name + ".tmp")
    tmp.write_text(json.dumps(bundle, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, out)
    print(f"{out}: {sum(len(v) for v in sets.values())} icons ({total} before), {out.stat().st_size / 1e6:.2f} MB")
    print("  " + summary(sets))
    return 0


if __name__ == "__main__":
    sys.exit(main())
