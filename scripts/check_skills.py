#!/usr/bin/env python3
from __future__ import annotations

import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"

DOC_SKILLS = {
    "work_brd",
    "work_prd",
    "work_doc",
    "work_dev_plan",
    "work_test_plan",
    "work_cr",
    "work_overview",
    "work_acceptance",
}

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

STALE_SKILL_NAMES = {
    "workd_prd",
    "work-dev_code",
}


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
        refs = re.findall(r"ref://skill/templates/([^\s`)]+)", text)
        if skill_name in DOC_SKILLS and not refs:
            fail(errors, f"{rel}: document-producing skill must reference a template")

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

    print(f"Skill checks passed. Checked {len(skill_files)} skills and {len(template_files)} templates.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
