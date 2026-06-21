# Agent Entry

This repository uses small task skills under `skills/*/SKILL.md` as the source of truth.

## How To Work
- Read `DEV.md` for the flow map before orchestrating a multi-step requirement.
- Use the smallest skill that matches the current task.
- Do not force the full product flow. Product work, engineering work, and application changes may use different paths.
- Produce Markdown documents from the matching `templates/*.md` file.
- Treat `.docs/records/<current_requirement_id>/` as the per-requirement workspace.
- Treat `.docs/overview/` as durable assets only for accepted changes: API docs, coding standards, and iteration log.

## Flow
- Vague idea: `work_brd`.
- Product requirement: `work_brd` -> `work_prd` -> optional `work_doc` -> `work_dev_plan`.
- Engineering/application change: `work_brd` -> `work_dev_plan`, adding `work_doc` only when architecture, API, data, migration, security, stability, or rollback risk appears.
- Implementation: `work_dev_plan` -> `work_dev_code`.
- Verification: `work_test_plan` -> `work_test_code` -> `work_cr` -> `work_acceptance`.
- Asset update: run `work_overview` only after acceptance allows it.

## Guardrails
- Do not call or recreate `work_init`.
- Do not use `agents/**/AGENT.yaml` as orchestration source. It is not the canonical format for this repository.
- Do not overwrite unrelated code or documents. Patch locally and report conflicts when safe merge is not possible.
- If a platform-specific agent file exists, keep it as a thin adapter that points back to `DEV.md` and `skills/*/SKILL.md`.
