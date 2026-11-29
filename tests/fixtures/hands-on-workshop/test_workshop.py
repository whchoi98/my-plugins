"""Generator and handbook packager of skills/hands-on-workshop: what they write and what they refuse.

Run by tests/structure/test-hands-on-workshop.sh with the bytecode cache outside skills/.
Carried over from the tests of the skill's source (whchoi98/my-workshop, tests/test_workshop.py).
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile

ROOT = Path(__file__).resolve().parents[3]
SKILL = ROOT / "skills" / "hands-on-workshop"


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


creator = load_module("workshop_creator", SKILL / "scripts/create_workshop.py")
packager = load_module("workshop_packager", SKILL / "assets/workshop-template/scripts/package_handbook.py")


class WorkshopFiles(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="hands-on-workshop-test-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)

    def site(self):
        site = self.root / "site"
        (site / "chapters").mkdir(parents=True)
        (site / "assets").mkdir()
        files = {
            "index.html": '<!doctype html><html lang="ko"><title>교재</title></html>',
            "chapters/00-start.html": '<h1 id="start">시작</h1>',
            "assets/reader.css": "body { color: #232f3e; }",
        }
        for name, text in files.items():
            (site / name).write_text(text, encoding="utf-8")
        marker = {
            "generator": "my-workshop/v1",
            "id": "sample-course",
            "title": "검증 예제",
            "pages": ["index.html", "chapters/00-start.html"],
            "files": sorted(files),
        }
        (site / ".workshop-site.json").write_text(json.dumps(marker), encoding="utf-8")
        return site

    def test_scaffold_is_self_contained_and_preserves_unicode_metadata(self):
        output = self.root / "공백 있는 교재"
        creator.create_workshop(output, '데이터와 "경계" 실습', "data-lab", "데이터")
        course = json.loads((output / "course.json").read_text(encoding="utf-8"))
        self.assertEqual(course["title"], '데이터와 "경계" 실습')
        self.assertEqual(course["id"], "data-lab")
        self.assertEqual(course["brand"], "데이터")
        self.assertTrue((output / "package-lock.json").is_file())
        self.assertTrue((output / "assets/fonts/OFL-NanumSquare.txt").is_file())
        self.assertTrue((output / "scripts/build.mjs").is_file())
        for chapter in course["chapters"]:
            self.assertTrue((output / f"chapters/{chapter['slug']}.md").is_file())
            self.assertTrue((output / f"prompts/{chapter['slug']}.md").is_file())
        for excluded in creator.OMIT:
            self.assertFalse((output / excluded).exists(), excluded)

    def test_scaffold_rejects_existing_output_and_invalid_identity_without_writes(self):
        output = self.root / "course"
        output.mkdir()
        sentinel = output / "participant-notes.md"
        sentinel.write_text("keep")
        with self.assertRaisesRegex(ValueError, "already exists"):
            creator.create_workshop(output, "실습", "course")
        self.assertEqual(sentinel.read_text(), "keep")
        absent = self.root / "new-parent" / "course"
        with self.assertRaisesRegex(ValueError, "lowercase slug"):
            creator.create_workshop(absent, "실습", "../private")
        self.assertFalse(absent.parent.exists())

    def test_scaffold_rejects_symlinks_and_template_overlap(self):
        real = self.root / "real"
        real.mkdir()
        alias = self.root / "alias"
        alias.symlink_to(real, target_is_directory=True)
        with self.assertRaisesRegex(ValueError, "symlink"):
            creator.create_workshop(alias / "course", "실습", "course")
        self.assertEqual(list(real.iterdir()), [])
        with self.assertRaisesRegex(ValueError, "overlap"):
            creator.create_workshop(creator.TEMPLATE / "nested-output", "실습", "course")
        # The skill folder is the plugin cache: no course is created anywhere inside it.
        with self.assertRaisesRegex(ValueError, "overlap"):
            creator.create_workshop(creator.SKILL / "my-course", "실습", "course")
        self.assertFalse((creator.SKILL / "my-course").exists())
        self.assertFalse((creator.TEMPLATE / "nested-output").exists())

    def test_scaffold_excludes_generated_state_and_refuses_symlink_assets(self):
        template = self.root / "template"
        template.mkdir()
        (template / "course.json").write_text('{"title": "sample"}')
        for name in ("node_modules", ".local", "site"):
            (template / name).mkdir()
            (template / name / "private.txt").write_text("not a plugin asset")
        with patch.object(creator, "TEMPLATE", template):
            output = self.root / "copy"
            creator.create_workshop(output, "실습", "course")
            self.assertEqual({p.name for p in output.iterdir()}, {"course.json"})
            (template / "leak.txt").symlink_to(template / ".local/private.txt")
            with self.assertRaisesRegex(ValueError, "symlink"):
                creator.create_workshop(self.root / "rejected", "실습", "course")
        self.assertFalse((self.root / "rejected").exists())

    def test_archive_is_deterministic_and_checksum_matches_exact_bytes(self):
        site = self.site()
        first, second = self.root / "one.zip", self.root / "two.zip"
        result = packager.package_handbook(site, first)
        packager.package_handbook(site, second)
        self.assertEqual(first.read_bytes(), second.read_bytes())
        digest = hashlib.sha256(first.read_bytes()).hexdigest()
        self.assertEqual(result["sha256"], digest)
        self.assertEqual(first.with_suffix(".zip.sha256").read_text(), f"{digest}  one.zip\n")
        with zipfile.ZipFile(first) as archive:
            self.assertEqual(set(archive.namelist()), {
                "sample-course/START-HERE.txt", "sample-course/index.html",
                "sample-course/chapters/00-start.html", "sample-course/assets/reader.css",
            })
            self.assertIn("검증 예제", archive.read("sample-course/START-HERE.txt").decode())
            self.assertNotIn(b".workshop-site.json", b"\n".join(name.encode() for name in archive.namelist()))

    def test_package_refuses_private_added_missing_and_linked_files_before_overwrite(self):
        site = self.site()
        output = self.root / "handbook.zip"
        output.write_bytes(b"previous-valid-output")
        unexpected = site / ".env"
        unexpected.write_text("fixture")
        with self.assertRaisesRegex(ValueError, "private"):
            packager.package_handbook(site, output)
        unexpected.unlink()
        asset = site / "assets/reader.css"
        asset.unlink()
        with self.assertRaisesRegex(ValueError, "missing a declared asset"):
            packager.package_handbook(site, output)
        asset.symlink_to(site / "index.html")
        with self.assertRaisesRegex(ValueError, "symlink"):
            packager.package_handbook(site, output)
        self.assertEqual(output.read_bytes(), b"previous-valid-output")

    def test_package_does_not_write_into_site_or_through_checksum_symlink(self):
        site = self.site()
        with self.assertRaisesRegex(ValueError, "outside"):
            packager.package_handbook(site, site / "handbook.zip")
        output = self.root / "handbook.zip"
        sentinel = self.root / "private.txt"
        sentinel.write_text("keep")
        output.with_suffix(".zip.sha256").symlink_to(sentinel)
        with self.assertRaisesRegex(ValueError, "regular ZIP"):
            packager.package_handbook(site, output)
        self.assertEqual(sentinel.read_text(), "keep")
        self.assertFalse(output.exists())

    def test_start_instructions_describe_only_included_folders_and_prompt_cards(self):
        site = self.site()
        output = self.root / "without-prompts.zip"
        packager.package_handbook(site, output)
        with zipfile.ZipFile(output) as archive:
            instructions = archive.read("sample-course/START-HERE.txt").decode()
        self.assertIn("chapters, assets", instructions)
        self.assertNotIn("prompts", instructions)
        self.assertNotIn("AI CLI", instructions)
        self.assertNotIn("reference", instructions)

        (site / "prompts").mkdir()
        (site / "prompts/00-start.md").write_text("이 장의 목표를 설명해 주세요.", encoding="utf-8")
        marker_path = site / ".workshop-site.json"
        marker = json.loads(marker_path.read_text())
        marker["files"].append("prompts/00-start.md")
        marker_path.write_text(json.dumps(marker), encoding="utf-8")
        output = self.root / "with-prompts.zip"
        packager.package_handbook(site, output)
        with zipfile.ZipFile(output) as archive:
            instructions = archive.read("sample-course/START-HERE.txt").decode()
            self.assertIn("sample-course/prompts/00-start.md", archive.namelist())
        self.assertIn("chapters, assets, prompts", instructions)
        self.assertIn("AI CLI", instructions)


if __name__ == "__main__":
    unittest.main()
