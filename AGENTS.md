# Agent Entry

This repository uses the Craft Super Code skills under `skills/*/SKILL.md` as
the source of truth.

## How To Work

- Read `DEV.md` for the flow map before orchestrating a multi-step task.
- Use the smallest stage that fits the current task. Do not run every stage.
- Artifacts land in `.scratch/<effort>/`; the project's durable documents
  (`CONTEXT.md`, `docs/domain/aggregates.md`, `docs/data/*`) are read when they
  exist and are never created just to satisfy a skill.
- Each stage has an explicit human gate. A stage that asks for confirmation
  waits for it.

## Flow

- Triage: `sc-classify`.
- Clarify: `sc-grill`, then `sc-model` for the domain map, then `sc-spec` for
  the short specification.
- Plan: `sc-tickets`.
- Implement: `sc-tdd`.
- Verify: `sc-review` and `sc-audit` as independent axes; `sc-retro` and
  `sc-learn` afterwards.

## Guardrails

- Do not use `agents/**/AGENT.yaml` as an orchestration source. The
  canonical format is `AGENTS.md` plus `skills/*/SKILL.md`.
- Do not overwrite unrelated code or documents. Patch locally and report
  conflicts when a safe merge is not possible.
- If a platform-specific agent file exists, keep it a thin adapter that points
  back to `DEV.md` and `skills/*/SKILL.md`.
