#!/usr/bin/env python3
"""Copy the standalone reader starter into a new directory without overwriting a course."""
from __future__ import annotations

import argparse
from datetime import date
import json
from pathlib import Path
import re
import shutil
import tempfile

SKILL = Path(__file__).resolve().parents[1]
TEMPLATE = SKILL / "assets" / "workshop-template"
OMIT = {"node_modules", "site", ".local", "__pycache__", ".DS_Store"}


def create_workshop(output: Path, title: str, course_id: str, brand: str = "My Workshop") -> Path:
    output = output.expanduser().absolute()
    if output.exists() or output.is_symlink():
        raise ValueError(f"Output already exists: {output}. Edit the existing course or choose a new directory.")
    if not title.strip() or not brand.strip():
        raise ValueError("Title and brand must contain text")
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", course_id):
        raise ValueError("Course ID must be a lowercase slug, for example api-basics")
    if any(path.is_symlink() for path in output.parents):
        raise ValueError("Choose an output path without symlink parents")
    # The skill folder is the plugin cache: a course is never created in it, above it or in its template.
    if SKILL == output or SKILL in output.parents or output in SKILL.parents:
        raise ValueError("Output must not overlap the skill folder or its bundled template")
    source_files = []
    for path in TEMPLATE.rglob("*"):
        relative = path.relative_to(TEMPLATE)
        if any(part in OMIT for part in relative.parts) or path.suffix == ".pyc":
            continue
        if path.is_symlink():
            raise ValueError(f"Unexpected template symlink: {relative}")
        if path.is_file():
            source_files.append((relative, path))
    if not source_files:
        raise ValueError("The plugin's workshop template is missing")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".hands-on-workshop-", dir=output.parent) as temporary:
        stage = Path(temporary) / "course"
        stage.mkdir()
        for relative, source in source_files:
            target = stage / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
        course_path = stage / "course.json"
        course = json.loads(course_path.read_text(encoding="utf-8"))
        course.update(id=course_id, title=title.strip(), brand=brand.strip(), updatedAt=date.today().isoformat())
        course_path.write_text(json.dumps(course, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        # Reserve a fresh directory; never adopt a concurrently created course.
        output.mkdir()
        try:
            for path in stage.iterdir():
                shutil.move(str(path), str(output / path.name))
        except BaseException:
            shutil.rmtree(output)
            raise
    return output


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True, help="A new workshop directory")
    parser.add_argument("--title", required=True, help="Course title")
    parser.add_argument("--id", required=True, help="Stable course slug, e.g. api-basics")
    parser.add_argument("--brand", default="My Workshop", help="Short sidebar brand")
    args = parser.parse_args()
    try:
        output = create_workshop(args.output, args.title, args.id, args.brand)
    except (ValueError, OSError) as error:
        parser.exit(2, f"Workshop: {error}\n")
    print(json.dumps({
        "output": str(output),
        "course": str(output / "course.json"),
        "starterOnly": True,
        "next": "Replace the example curriculum with the target project's lessons, then run npm ci, npm run check, npm run package.",
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
