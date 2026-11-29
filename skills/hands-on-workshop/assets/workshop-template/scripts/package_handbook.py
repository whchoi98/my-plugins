#!/usr/bin/env python3
"""Package only the generated reading material for a local PC, never deployment state."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ASSET_SUFFIXES = {".css", ".js", ".svg", ".png", ".ico", ".woff", ".woff2", ".txt"}


def package_handbook(site, output):
    site, output = Path(site), Path(output)
    checksum = output.with_suffix(output.suffix + ".sha256")
    if (not site.is_dir()
            or any(p.is_symlink() for p in (site, *site.parents, output, *output.parents, checksum))):
        raise ValueError("Use a generated site directory and a regular ZIP output path")
    site_root, output_path = site.resolve(), output.resolve()
    if site_root == output_path or site_root in output_path.parents:
        raise ValueError("Write the ZIP outside the site directory")
    marker = site / ".workshop-site.json"
    if not marker.is_file() or marker.is_symlink() or marker.stat().st_size > 65536:
        raise ValueError("Build the workshop site before packaging")
    manifest = json.loads(marker.read_text())
    if manifest.get("generator") != "my-workshop/v1":
        raise ValueError("Unexpected site generator")
    folder = manifest.get("id")
    if not isinstance(folder, str) or not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", folder):
        raise ValueError("The site needs a valid course ID")
    pages = manifest.get("pages")
    if (not isinstance(pages, list) or not all(isinstance(name, str) for name in pages)
            or "index.html" not in pages or len(pages) != len(set(pages))):
        raise ValueError("The site page manifest is incomplete")
    for name in pages:
        if (PurePosixPath(name).is_absolute() or "\\" in name
                or PurePosixPath(name).as_posix() != name
                or any(part.startswith(".") for part in PurePosixPath(name).parts)
                or not re.fullmatch(r"(?:index|(?:chapters|reference)/[a-z0-9-]+)\.html", name)
                or not (site / name).is_file()):
            raise ValueError("The generated site is missing a declared page")
    declared = manifest.get("files")
    if (not isinstance(declared, list) or not all(isinstance(name, str) for name in declared)
            or len(declared) != len(set(declared)) or not set(pages).issubset(declared)):
        raise ValueError("The generated file manifest is incomplete")
    files, total = [], 0
    for path in sorted(site.rglob("*")):
        if path.is_symlink():
            raise ValueError("Do not package symlinks")
        if not path.is_file():
            continue
        relative = path.relative_to(site).as_posix()
        if relative == ".workshop-site.json":
            continue
        parts = PurePosixPath(relative).parts
        allowed = (relative in pages
                   or relative in {"manifest.webmanifest", "sw.js"}
                   or (parts[0] == "assets" and path.suffix.lower() in ASSET_SUFFIXES)
                   or (len(parts) == 2 and parts[0] == "prompts" and path.suffix == ".md"))
        if relative not in declared or not allowed or any(part.startswith(".") for part in parts):
            raise ValueError("Unexpected or private file in site: " + relative)
        total += path.stat().st_size
        if total > 64 * 1024 * 1024:
            raise ValueError("Handbook exceeds the expected static-file size")
        files.append((relative, path))
    if set(declared) != {name for name, _ in files}:
        raise ValueError("The generated site is missing a declared asset; rebuild before packaging")
    folders = [folder_name for folder_name in ("chapters", "reference", "assets", "prompts")
               if any(name.startswith(folder_name + "/") for name, _ in files)]
    has_prompts = "prompts" in folders
    instructions = (
        f"{manifest.get('title', folder)}\n로컬 PC 교재\n\n"
        "1. ZIP을 압축 해제합니다. 압축 파일 안에서 index.html만 직접 열지 마세요.\n"
        f"2. {folder}/index.html을 브라우저로 엽니다.\n"
        f"3. {', '.join(folders)} 폴더를 함께 유지합니다.\n"
        "4. 명령은 각 장에 적힌 작업 폴더와 실행 환경에서 실행합니다.\n"
        "5. 대상 프로젝트의 소스와 실습 도구는 교재와 별도로 준비합니다.\n\n"
        "이 묶음은 읽기용입니다. 실습 설정, 자격 증명, DB, 실행 환경은 포함하지 않습니다.\n"
        + ("prompts/*.md는 선택한 AI CLI에 전달할 프롬프트 카드입니다.\n" if has_prompts else "")
        + "HTTPS 사이트에서는 워크숍을 설치하고 챕터를 오프라인으로 읽을 수 있습니다.\n"
        "압축 해제한 file:// 교재도 그대로 읽을 수 있으며 서비스워커는 등록하지 않습니다.\n"
    ).encode("utf-8")
    output.parent.mkdir(parents=True, exist_ok=True)
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(prefix=".handbook-", suffix=".zip", dir=output.parent, delete=False) as temp:
            temporary = Path(temp.name)
        with zipfile.ZipFile(temporary, "w", zipfile.ZIP_DEFLATED) as archive:
            for name, contents in [("START-HERE.txt", instructions),
                                   *((name, path.read_bytes()) for name, path in files)]:
                info = zipfile.ZipInfo(folder + "/" + name, date_time=(1980, 1, 1, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o100644 << 16
                archive.writestr(info, contents)
        temporary.chmod(0o644)
        temporary.replace(output)
        temporary = None
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)
    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    checksum.write_text(digest + "  " + output.name + "\n", encoding="utf-8")
    return {"archive": str(output), "entryPoint": folder + "/index.html", "files": len(files) + 1,
            "pages": len(pages), "bytes": output.stat().st_size, "sha256": digest,
            "cloudDeploymentIncluded": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--site", type=Path, default=ROOT / "site")
    parser.add_argument("--output", type=Path,
                        default=ROOT / ".local/downloads/handbook.zip")
    args = parser.parse_args()
    print(json.dumps(package_handbook(args.site, args.output), ensure_ascii=False, indent=2))


if __name__ == "__main__":
    try:
        main()
    except (ValueError, FileNotFoundError) as error:
        print("Handbook: " + str(error), file=sys.stderr)
        raise SystemExit(2) from None
