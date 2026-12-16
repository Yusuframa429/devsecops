"""Check relative Markdown links in reports and repository navigation."""

import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"\]\(<?([^\s)>]+)>?(?:\s+\"[^\"]*\")?\)")
FENCE = re.compile(r"^\s*(```+|~~~+)")


def report_files():
    yield ROOT / "README.md"
    for directory in ("praktikum", "projects", "tugas"):
        for file in (ROOT / directory).rglob("*.md"):
            if "reports" not in file.relative_to(ROOT).parts:
                yield file


def check_file(file):
    fence = None
    for number, line in enumerate(file.read_text(encoding="utf-8").splitlines(), 1):
        marker = FENCE.match(line)
        if marker:
            if fence is None:
                fence = marker[1]
            elif marker[1].startswith(fence):
                fence = None
            continue
        if fence is not None:
            continue
        for match in LINK.finditer(line):
            target = urlsplit(match[1])
            if target.scheme or target.netloc or not target.path:
                continue
            path = (file.parent / unquote(target.path)).resolve()
            if not path.is_relative_to(ROOT) or not path.exists():
                yield f"{file.relative_to(ROOT)}:{number}: {match[1]}"


def main():
    files = sorted(report_files())
    errors = [error for file in files for error in check_file(file)]
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print(f"Checked relative links in {len(files)} Markdown files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
