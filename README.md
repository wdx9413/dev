# Craft Super Code Skills

This repository ships the Craft Super Code skill set: one skill per stage of
a development task, a shared reference library, and the scripts that do the
mechanical checks.

The source of truth is:

- `skills/*/SKILL.md`: the stage skills
- `references/*.md`: shared guidance the skills read on demand
- `commands/*.md`: slash commands for the same stages
- `agents/*.md`: the review axes, run in parallel
- `scripts/*.mjs`: stack detection, quality gates, artifact checks
- `AGENTS.md`: platform-neutral agent entry
- `DEV.md`: the flow map and the maintenance guide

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

By default, the init scripts link this repository's `skills` directory to
Cursor and Trae skill directories. Existing non-symlink targets are skipped
instead of overwritten.

## Validate

macOS / Linux:

```bash
python3 scripts/check_skills.py
node scripts/validate-skills.mjs
```

Windows:

```powershell
py -3 scripts\check_skills.py
powershell -ExecutionPolicy Bypass -File .\scripts\check_skills.ps1
node scripts\validate-skills.mjs
```

`check_skills.py` checks that every skill declares a name and a description,
that no skill carries a phrase allowing it to overwrite a file without asking,
and that every path a skill or a reference points at **inside this package**
still exists. `validate-skills.mjs` checks each skill's own frontmatter
contract.

## Flow

Super Code routes a task to the stage that fits it rather than running every
stage:

- Triage: `sc-classify` decides the effort and the route
- Clarify: `sc-grill` asks the questions that would otherwise be guessed
- Model: `sc-model` maps the domain, aggregates and invariants
- Specify: `sc-spec` writes the short spec (`What to build`)
- Plan: `sc-tickets` splits the work into tickets
- Implement: `sc-tdd` drives the change test-first
- Verify: `sc-review` and `sc-audit` check the result
- Operate: `sc-loop`, `sc-orchestrate`, `sc-retro`, `sc-learn`

Artifacts land in `.scratch/<effort>/`. The project's own durable documents
(`CONTEXT.md`, `docs/domain/aggregates.md`, `docs/data/*`) are read when they
exist and are never required by the skills.
