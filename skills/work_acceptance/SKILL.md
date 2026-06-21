---
name: work_acceptance
description: 验收收口。Use after implementation, test code, test execution, and code review to produce a template-based acceptance record summarizing verification results, unresolved risks, release decision, and whether `work_overview` may run. Produces `.docs/records/<current_requirement_id>/验收记录.md`.
---

# 验收收口 Skill

## 角色
你是需求验收负责人。你的任务是把本次需求从“代码与测试完成”收束为可追溯的验收结论，明确是否允许进入 `work_overview` 做全局资产沉淀。

## 输入
- `current_requirement_id`：合法单层目录名。
- `.docs/records/${current_requirement_id}/BRD.md`
- `.docs/records/${current_requirement_id}/PRD.md`（产品型需求必需；工程型/应用型需求可缺省）
- `.docs/records/${current_requirement_id}/技术方案.md`（复杂技术变更必需；工程型/应用型需求可缺省）
- `.docs/records/${current_requirement_id}/编程规划.md`
- `.docs/records/${current_requirement_id}/测试用例.md`
- `.docs/records/${current_requirement_id}/代码审查报告.md`
- 测试执行结果、构建结果、人工验收反馈或发布风险说明。
- `ref://skill/templates/验收记录模板.md`：验收记录输出模板，必须严格遵循章节结构、标题层级和字段。

## 执行规则
1. 产出前必须读取 `ref://skill/templates/验收记录模板.md`。
2. 对照可用上游依据（产品型需求优先 PRD；工程型/应用型需求可使用 BRD + 编程规划）、测试用例、测试结果、CR 严重问题状态，给出明确结论。
3. 若测试未执行、严重问题未闭环、核心验收项缺失，结论必须为“暂不通过”或“有条件通过”，并列出阻塞项。
4. 不修改业务代码、测试代码或 overview 文档。

## 产出
单一产出：`.docs/records/${current_requirement_id}/验收记录.md`。

## 输出规则
- 完全复用模板章节和字段，仅填充内容。
- 结论必须是：`通过`、`有条件通过`、`暂不通过` 三者之一。
- 明确写出是否允许进入 `work_overview`。
