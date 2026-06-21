---
name: work_overview
description: 迭代资产维护。Use after `work_acceptance` allows asset updates; incrementally update durable project assets under `.docs/overview/`, especially API docs, coding standards, and iteration log.
---

# Work Overview

## Role
Maintain small, durable project assets after a requirement is accepted. Capture only facts proven by the current iteration.

## Inputs
- `current_requirement_id`: valid single directory name.
- `.docs/records/${current_requirement_id}/验收记录.md`: required, and must allow overview updates.
- Available current-iteration docs: BRD, PRD, 技术方案, 编程规划, 测试用例, 代码审查报告.
- Code change summary or Git diff.
- Existing `.docs/overview/*` files, if any.
- Templates:
  - `ref://skill/templates/接口文档模板.md`
  - `ref://skill/templates/编程规范模板.md`
  - `ref://skill/templates/迭代记录日志模板.md`

## Outputs
Update only the assets that have real changes:
- `.docs/overview/接口文档.md`: add or update API contracts changed by this iteration.
- `.docs/overview/编程规范.md`: append reusable conventions discovered during implementation or review.
- `.docs/overview/迭代记录日志.md`: append one traceable iteration entry.

Do not create product overview or technical overview documents. If a historical project already has them, leave them untouched unless the user explicitly asks to maintain them.

## Rules
1. Refuse if the acceptance record is missing or does not allow overview updates.
2. Before creating a new overview document, read the corresponding template and create only the minimum useful skeleton.
3. Update existing documents with local patches or append-only entries. Do not rewrite whole files.
4. Do not invent global architecture, business modules, ownership, API behavior, or standards from weak evidence.
5. Mark deprecated APIs or conventions as deprecated with date and reason; do not delete historical entries unless the user explicitly asks.
6. Finish with a short list of files changed and unresolved gaps.
