#!/usr/bin/env python3
"""Validate the skill set this repository ships.

The skills come from Craft Super Code: a stage per step, a shared reference
library, and scripts that do the mechanical checks. This gate keeps the
package honest in two ways:

- every skill declares a name and a description, and none carries a phrase
  that would let it overwrite someone's file without asking;
- every path a skill or a reference points at **inside the package** exists.
  The second rule is the one that matters: a skill that reads
  `references/gates.md` is fine until that file is renamed, and nothing else
  in the build notices.

Paths under `docs/` other than the package's own design notes, and files like
`CONTEXT.md`, belong to the project that uses the skills. A skill says "if
present" about those, so the gate does not require them.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"
REFERENCES_DIR = ROOT / "references"

# Paths the package ships itself. A skill that names one of these must find it.
PACKAGED_PREFIXES = ("references/", "scripts/", "hooks/", "docs/design/")

# A skill mentions these; they live in the project that uses the skills.
PROJECT_OWNED = ("docs/", "CONTEXT.md", "CONTEXT-MAP.md", "CONSTRAINTS.md", "aggregates.md")

TEMPLATE_FIELDS = {
    "doc_type",
    "template_version",
    "id",
    "status",
    "owner",
    "source_docs",
    "depends_on",
    "updated_at",
}

UNSAFE_PHRASES = {
    "default override",
    "force overwrite",
    "direct overwrite",
    "delete conflict file",
    "delete original file",
    "without confirmation",
    "no confirmation",
    "override strategy",
    "Remove-Item -Recurse",
}

DEPRECATED_AGENT_FILES = {
    "AGENT.yaml",
    "AGENT.yml",
}

# Names of the skills this repository used before Craft Super Code replaced
# them. A leftover mention means a document still points at a skill nobody has.
STALE_SKILL_NAMES = {
    "workd_prd",
    "work-dev_code",
    "work_brd",
    "work_prd",
    "work_doc",
    "work_dev_plan",
    "work_dev_code",
    "work_test_plan",
    "work_test_code",
    "work_cr",
    "work_acceptance",
    "work_overview",
}

PATH_REFERENCE = re.compile(
    r"(?<![\w./-])((?:references|scripts|hooks|docs)/[A-Za-z0-9_./-]+\.(?:md|mjs|json|yaml|yml))"
)


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig")


def has_frontmatter(text: str) -> bool:
    return text.startswith("---\n") or text.startswith("---\r\n")


def frontmatter(text: str) -> str:
    if not has_frontmatter(text):
        return ""
    normalized = text.replace("\r\n", "\n")
    parts = normalized.split("---\n", 2)
    return parts[1] if len(parts) >= 3 else ""


def fail(errors: list[str], message: str) -> None:
    errors.append(message)


def packaged_reference(reference: str) -> bool:
    """Whether the package ships this path, rather than the user's project."""
    if reference.startswith(PROJECT_OWNED) and not reference.startswith("docs/design/"):
        return False
    return reference.startswith(PACKAGED_PREFIXES)


def check_references(errors: list[str], path: Path, text: str) -> None:
    for reference in sorted(set(PATH_REFERENCE.findall(text))):
        if not packaged_reference(reference):
            continue
        if not (ROOT / reference).exists():
            fail(errors, f"{path.relative_to(ROOT).as_posix()}: references a packaged file that does not exist: {reference}")


def main() -> int:
    errors: list[str] = []
    skill_files = sorted(SKILLS_DIR.glob("*/SKILL.md"))

    if not skill_files:
        fail(errors, "No skill files found under skills/*/SKILL.md")

    for skill_file in skill_files:
        text = read_text(skill_file)
        rel = skill_file.relative_to(ROOT).as_posix()
        fm = frontmatter(text)

        if not fm:
            fail(errors, f"{rel}: missing YAML frontmatter")
        if not re.search(r"(?m)^name:\s*\S+", fm):
            fail(errors, f"{rel}: missing name")
        if not re.search(r"(?m)^description:\s*.+", fm):
            fail(errors, f"{rel}: missing description")

        skill_name = skill_file.parent.name
        if fm and not re.search(rf"(?m)^name:\s*{re.escape(skill_name)}\s*$", fm):
            fail(errors, f"{rel}: frontmatter name must match its directory: {skill_name}")

        refs = re.findall(r"ref://skill/templates/([^\s`)]+)", text)
        for ref in refs:
            if "*" in ref:
                continue
            template_path = skill_file.parent / "templates" / ref.strip(".,;:")
            if not template_path.exists():
                fail(errors, f"{rel}: referenced template missing: {template_path.relative_to(ROOT).as_posix()}")

        lower_text = text.lower()
        for phrase in UNSAFE_PHRASES:
            if phrase.lower() in lower_text:
                fail(errors, f"{rel}: unsafe phrase found: {phrase}")

        check_references(errors, skill_file, text)

    for reference_file in sorted(REFERENCES_DIR.glob("*.md")):
        text = read_text(reference_file)
        rel = reference_file.relative_to(ROOT).as_posix()
        check_references(errors, reference_file, text)
        for path in re.findall(r"\.\./(docs/[A-Za-z0-9_./-]+\.md)", text):
            if not (ROOT / path).exists():
                fail(errors, f"{rel}: references a packaged file that does not exist: {path}")

    if (SKILLS_DIR / "work_init").exists():
        fail(errors, "skills/work_init must remain removed; use work_brd or work_overview")

    for agent_file in (ROOT / "agents").glob("**/*"):
        if agent_file.is_file() and agent_file.name in DEPRECATED_AGENT_FILES:
            fail(errors, f"{agent_file.relative_to(ROOT).as_posix()}: deprecated agent manifest; use AGENTS.md or platform-specific thin adapters")

    scan_files = list(ROOT.glob("*.md")) + list(SKILLS_DIR.glob("**/*.md"))
    for path in scan_files:
        if not path.is_file():
            continue
        text = read_text(path)
        rel = path.relative_to(ROOT).as_posix()
        for stale in STALE_SKILL_NAMES:
            if stale in text:
                fail(errors, f"{rel}: stale skill reference found: {stale}")

    template_files = sorted(SKILLS_DIR.glob("*/templates/*.md"))
    for template_file in template_files:
        text = read_text(template_file)
        rel = template_file.relative_to(ROOT).as_posix()
        fm = frontmatter(text)
        if not fm:
            fail(errors, f"{rel}: template missing YAML frontmatter")
            continue
        for field in TEMPLATE_FIELDS:
            if not re.search(rf"(?m)^{re.escape(field)}\s*:", fm):
                fail(errors, f"{rel}: template missing field: {field}")

    if errors:
        print("Skill checks failed:")
        for error in errors:
            print(f"- {error}")
        return 1

    print(f"Skill checks passed. Checked {len(skill_files)} skills, {len(template_files)} templates and {len(sorted(REFERENCES_DIR.glob('*.md')))} references.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
