# AI 产研流程 Skills 速览

本仓库用**需求澄清 → 必要设计 → 编程规划 → 代码实现 → 测试 → 评审 → 验收 → 资产沉淀**来驱动研发。约定写在 `skills/*/SKILL.md` 中，Agent 应按各 Skill 的输入、产出路径和安全规则执行。

**文档根目录**：`.docs/`。  
**需求目录**：`.docs/records/<current_requirement_id>/`。  
**全局资产目录**：`.docs/overview/`。  
**需求标识 `current_requirement_id`**：推荐 `REQ-YYYYMMDD-XXX`，也允许自定义；必须是合法单层目录名，不能包含 `/`、`\`、`..` 等路径片段。

`work_init` 已移除。新流程用 `work_brd` 承接模糊想法，用 `work_overview` 在验收后增量沉淀少量长期资产。

**模板总则**：凡是产出或新建 Markdown 文档，都必须使用对应 skill 的 `templates/*.md` 文件；没有模板就先补模板，再产出文档。更新已有文档时优先沿用原结构，新增章节也要对齐模板。

**Agent 入口总则**：`skills/*/SKILL.md` 是能力事实来源，`AGENTS.md` 是平台中立的薄入口。不要使用 `agents/**/AGENT.yaml` 作为流程编排源；不同平台只做薄适配，避免复制一套容易过期的总流程。

## 挂载 Skills

将本仓库的 `skills` 目录链到编辑器的 skills 目录。脚本会自动识别当前仓库目录，默认挂载到 Cursor 和 Trae。

macOS / Linux：

```bash
sh ./scripts/init.sh
```

Windows PowerShell：

```powershell
.\scripts\init.ps1
```

如果目标目录已存在且不是软链接/目录联接，脚本会跳过并提示；先备份或改名后再运行即可。

## 平台兼容

| 平台 | 推荐方式 | 注意事项 |
|---|---|---|
| Codex | 使用 `skills/*/SKILL.md` 与根目录 `AGENTS.md` | `agents/openai.yaml` 只适合作为 UI 元数据，不承载流程规则 |
| Claude Code | 把 `AGENTS.md`/`DEV.md` 的核心规则转成 `.claude/agents/*.md` 薄适配文件 | Claude 的 agent 文件应回指本仓库 skills，不复制完整流程 |
| Trae | 挂载或同步 `skills` 目录 | 仅在确认 Trae 支持某种 agent manifest 后再新增对应文件 |

跨平台的稳定层是 Markdown 指令和模板，不是某个厂商的 `AGENT.yaml`。

## 校验 Skills

macOS / Linux 优先使用 Python 3：

```bash
python3 scripts/check_skills.py
```

Windows 可使用 Python Launcher 或 PowerShell：

```powershell
py -3 scripts\check_skills.py
```

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check_skills.ps1
```

校验项包括：Skill frontmatter、模板引用、模板元数据、`work_init` 移除状态，以及危险覆盖/删除措辞。

## Skill 流程

| 顺序 | Skill | 使用场景 | 主要产出 |
|------|-------|----------|----------|
| 0 | `work_brd` | 模糊想法、业务痛点、头脑风暴、客户反馈，需要先澄清方向 | `.docs/records/<id>/BRD.md` |
| 1 | `work_prd` | BRD 已确认，或需求范围已足够清楚，需要落成 PRD | `.docs/records/<id>/PRD.md` |
| 2 | `work_doc` | PRD/BRD 已确认，且触发技术方案条件 | `.docs/records/<id>/技术方案.md` |
| 3 | `work_dev_plan` | BRD/PRD/技术方案之一已确认，需要可执行编程拆解；工程型需求可从 BRD 直接进入 | `.docs/records/<id>/编程规划.md` |
| 4 | `work_dev_code` | 按编程规划实现业务代码；默认最小增量 patch，不写测试 | 业务/核心代码 |
| 5 | `work_test_plan` | 基于设计和 Git diff 生成测试用例文档 | `.docs/records/<id>/测试用例.md` |
| 6 | `work_test_code` | 根据测试用例写单测/集成测试 | 测试源码 |
| 7 | `work_cr` | 代码质量审查，输出问题和修复建议 | `.docs/records/<id>/代码审查报告.md` |
| 8 | `work_acceptance` | 汇总测试、CR、验收反馈，给出是否可收口的结论 | `.docs/records/<id>/验收记录.md` |
| 9 | `work_overview` | 验收允许后，增量维护接口文档、编程规范和迭代记录 | `.docs/overview/*.md` |
| - | `agent-browser` | 需要浏览器自动化、截图、抓页、填表 | 无固定 `.docs` 产出 |

## 流程分型

不是所有需求都需要完整产品设计。先用 `work_brd` 判断需求类型，再选择最短但可追溯的流程。

**产品型需求**：影响用户体验、业务流程、权限规则、计费/数据口径、对外接口契约，或需要多方评审。  
推荐流程：`work_brd` → `work_prd` → `work_doc` → `work_dev_plan` → 后续闭环。

**工程型/应用型需求**：缺陷修复、技术债治理、脚本/工具、配置调整、日志/监控、性能优化、依赖升级、内部重构、小范围适配，不新增用户可感知产品能力。  
推荐流程：`work_brd` → `work_dev_plan` → `work_dev_code` → `work_test_plan` → `work_test_code` → `work_cr` → `work_acceptance` → `work_overview`。

**技术方案触发条件**：涉及架构边界、数据模型、跨服务接口、中间件、迁移兼容、安全/稳定性风险、回滚策略时，必须补 `work_doc`。否则可在 `work_dev_plan` 中直接写清落地设计。

**PRD 触发条件**：涉及用户场景、交互流程、业务规则、角色权限、验收口径需要产品/业务确认时，必须补 `work_prd`。否则 BRD 足够承接目标、范围和验收方向。

## 常见情况怎么用

**只有一个想法**：先用 `work_brd`。它像 brainstorming：复述理解、追问关键缺口、收敛方向，用户确认后才写 `BRD.md`。

**已有明确需求**：可以跳过 `work_brd`，直接用 `work_prd`。但如果 PRD 过程中发现目标用户、业务边界、指标或规则不清，应退回 `work_brd`。

**已有 BRD**：从 `work_prd` 开始。PRD 应优先对齐 BRD，少量缺口可追问。

**应用型/工程型需求**：可以跳过 PRD 和技术方案，直接从 `work_dev_plan` 开始，但 BRD 必须写清目标、范围、验收方向和风险。如果编程规划时发现架构/接口/数据风险，再补 `work_doc`。

**历史项目没有 `.docs/overview`**：不需要初始化全量文档。先进入当前需求流程；本次迭代验收后，只让 `work_overview` 创建本次确实需要的接口文档、编程规范或迭代记录。

**历史项目原来会调用 `work_init`**：改成下面的迁移方式：
1. 若只是要开新需求：`work_brd` → `work_prd` → `work_doc` → 后续开发闭环。
2. 若只是要补长期资产：让 Agent 读取现有代码和文档，然后直接用 `work_overview` 创建或增量更新接口文档、编程规范、迭代记录。
3. 若旧脚本硬编码 `work_init`：把调用映射到 `work_brd`（新需求入口）或 `work_overview`（资产补全入口），不要保留兼容壳 skill，避免继续触发旧行为。

**只改代码不补文档**：不推荐。至少需要 `编程规划.md` 或等价明确计划；否则 `work_dev_code` 应拒绝或先补计划。

**没有编程规范**：`work_dev_code` 优先读现有代码风格；缺少 `.docs/overview/编程规范.md` 时应提示风险。迭代结束后用 `work_overview` 补最小规范沉淀。

**测试范围怎么定**：`work_test_plan` 默认扫描工作区和暂存区 diff；如要比较分支或提交，显式传 `git_diff_params`。

## 阶段门禁

- `work_brd`：业务目标、用户、范围、核心规则和待确认问题清楚。
- `work_prd`：功能范围、流程、验收标准可交给研发和测试。
- `work_doc`：架构、接口、数据、异常和落地边界清楚。
- `work_dev_plan`：任务拆分、文件范围、依赖和质量约束清楚；若跳过 PRD/技术方案，必须在规划中说明跳过理由和依据。
- `work_dev_code`：实现已按最小增量写入；冲突未默认覆盖；可运行性已验证或说明无法验证。
- `work_test_plan`：用例覆盖设计点和本次代码变更。
- `work_test_code`：测试代码已写入并尽量执行。
- `work_cr`：严重问题闭环或明确阻塞。
- `work_acceptance`：测试、CR、需求验收项（PRD/BRD/编程规划）和风险已汇总，并明确是否允许进入 overview。
- `work_overview`：只把已验收变化增量写入 overview，并可追溯到 `<id>`。

## 最小口诀

想法不清 → `work_brd`。  
产品型需求 → `work_prd` → `work_doc`。  
工程型需求 → `work_brd` → `work_dev_plan`。  
要技术设计 → `work_doc`。  
要开发 → `work_dev_plan` → `work_dev_code`。  
要测试 → `work_test_plan` → `work_test_code`。  
要收尾 → `work_cr` → `work_acceptance` → `work_overview`。
