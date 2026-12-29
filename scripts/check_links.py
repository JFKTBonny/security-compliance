#!/usr/bin/env python3
"""Check that relative links and heading anchors in Markdown files work."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
CODE_BLOCK = re.compile(r"^ *```.*?^ *```", re.MULTILINE | re.DOTALL)


def read(path):
    return CODE_BLOCK.sub("", path.read_text(encoding="utf-8"))


def anchors(path):
    """Return the anchors GitHub creates for a file's headings."""
    found = set()
    for heading in re.findall(r"^#+ +(.+?) *$", read(path), re.MULTILINE):
        slug = re.sub(r"[^\w\- ]", "", heading.lower()).replace(" ", "-")
        candidate, count = slug, 0
        while candidate in found:
            count += 1
            candidate = f"{slug}-{count}"
        found.add(candidate)
    return found


def main():
    files = [p for p in ROOT.rglob("*.md") if ".terraform" not in p.parts]
    errors, checked = [], 0
    for source in sorted(files):
        for link in LINK.findall(read(source)):
            if re.match(r"[a-z]+:", link):
                continue
            checked += 1
            path, _, anchor = link.partition("#")
            target = (source.parent / path).resolve() if path else source
            if not target.exists():
                errors.append(f"{source.relative_to(ROOT)}: missing {link}")
            elif anchor and target.suffix == ".md" and anchor not in anchors(target):
                errors.append(f"{source.relative_to(ROOT)}: no heading for {link}")
    print("\n".join(errors) or f"{checked} links OK in {len(files)} files")
    return bool(errors)


if __name__ == "__main__":
    sys.exit(main())
