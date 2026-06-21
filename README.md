# AI Product & Engineering Skills

This repository contains a lightweight skill set for AI-assisted product and engineering work.

The source of truth is:

- `skills/*/SKILL.md`: task-specific skills
- `skills/*/templates/*.md`: document templates
- `AGENTS.md`: platform-neutral agent entry
- `DEV.md`: full workflow and maintenance guide

## Quick Start

Mount the skills directory into supported editors or agents.

macOS / Linux:

```bash
sh ./scripts/init.sh
```

Windows PowerShell:

```powershell
.\scripts\init.ps1
```

By default, the init scripts link this repository's `skills` directory to Cursor and Trae skill directories. Existing non-symlink targets are skipped instead of overwritten.

## Validate

macOS / Linux:

```bash
python3 scripts/check_skills.py
```

Windows:

```powershell
py -3 scripts\check_skills.py
powershell -ExecutionPolicy Bypass -File .\scripts\check_skills.ps1
```

## Flow

- Vague idea: `work_brd`
- Product requirement: `work_brd -> work_prd -> work_doc -> work_dev_plan`
- Engineering/application change: `work_brd -> work_dev_plan`
- Implementation: `work_dev_plan -> work_dev_code`
- Verification: `work_test_plan -> work_test_code -> work_cr -> work_acceptance`
- Durable asset update: `work_overview`

Not every request needs the full product flow. Use the shortest traceable path that fits the work.
