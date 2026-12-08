# Craft Super Code 流程速览

本仓库用 **判档 → 澄清 → 建模 → 写 spec → 拆票 → TDD → 审查 → 收尾** 驱动研发。每个阶段是一个独立 skill，约定写在 `skills/*/SKILL.md` 中，Agent 按各 skill 的输入、产出路径和人工门禁执行。

**唯一入口**：`super-code`（skill）或 `/super-code`（斜杠命令）。它只做三件事：判定档位、选下一个阶段、把控制权交回人；它不替用户做决策，也不自动跑完整链。

**产物目录**：`.scratch/<effort>/`（spec、issues、审计记录等）。
**项目资产**：根 `CONTEXT.md`、`docs/domain/aggregates.md`、`docs/data/*` 等属于使用方项目，存在就读，不存在就跳过——skill 不要求它们存在。

**Agent 入口总则**：`skills/*/SKILL.md` 是能力事实来源，`AGENTS.md` 是平台中立的薄入口。不要使用 `agents/**/AGENT.yaml` 作为流程编排源；不同平台只做薄适配。

## 挂载 Skills

将本仓库的 `skills` 目录链到编辑器的 skills 目录。脚本默认挂载到 Cursor 和 Trae。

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
| Codex | 使用 `skills/*/SKILL.md` 与根目录 `AGENTS.md` | `skills/*/agents/openai.yaml` 只适合作为 UI 元数据，不承载流程规则 |
| Claude Code | 把 `AGENTS.md`/`DEV.md` 的核心规则转成 `.claude/agents/*.md` 薄适配文件 | Claude 的 agent 文件应回指本仓库 skills，不复制完整流程 |
| Trae | 挂载或同步 `skills` 目录 | 仅在确认 Trae 支持某种 agent manifest 后再新增对应文件 |

跨平台的稳定层是 Markdown 指令和参考文档，不是某个厂商的 `AGENT.yaml`。

## 校验 Skills

macOS / Linux：

```bash
python3 scripts/check_skills.py
node scripts/validate-skills.mjs
```

Windows：

```powershell
py -3 scripts\check_skills.py
powershell -ExecutionPolicy Bypass -File .\scripts\check_skills.ps1
node scripts\validate-skills.mjs
```

校验项包括：Skill frontmatter（`name`/`description` 且与目录同名）、**包内引用路径必须存在**（`references/`、`scripts/`、`hooks/`、`docs/design/`）、模板元数据、危险覆盖/删除措辞，以及对已移除的旧 skill 名的残留引用。

## Skill 流程

| 顺序 | Skill | 使用场景 | 主要产出 |
|------|-------|----------|----------|
| - | `super-code` | 不知道从哪一步开始，或需要判断该走哪条路径 | 档位与下一步建议 |
| 0 | `sc-classify` | 判档：单文件小改、模块内改动、跨模块、雾状大任务 | 档位与路线 |
| 1 | `sc-grill` | 澄清那些会被"猜"出来的问题 | 澄清记录 |
| 2 | `sc-model` | 领域模型、聚合与不变量（L2 起走全套） | 领域模型增量 |
| 3 | `sc-spec` | 把澄清结果综合成短 spec：做什么、不做什么、怎么验证 | `.scratch/<effort>/spec.md` |
| 4 | `sc-tickets` | L2+：把 spec 拆成可独立验证的票据 | `.scratch/<effort>/issues/` |
| 5 | `sc-tdd` | 按 spec 实现，测试先行 | 代码与测试 |
| 6 | `sc-review` | 与 spec 对齐、编码标准两个轴并行审查 | 审查结论 |
| 7 | `sc-audit` | 深度审计：缺陷、回归、安全、错误路径 | 审计结论 |
| 8 | `sc-retro` | 收尾复盘 | 复盘记录 |
| 9 | `sc-learn` | 把已确认的经验沉淀成学习记录 | 学习记录 |
| - | `sc-loop` | 有界迭代：反复执行直到收敛 | 迭代记录 |
| - | `sc-orchestrate` | 多会话/多角色并行编排 | 编排记录 |

## 流程分型

不是所有任务都需要完整流程。`sc-classify` 先判档，再走最短但可追溯的路径。

**L0（单文件、错字、明确 bug、无行为变化）**：直接改 → lint + focused tests → 轻量 review。不需要 spec。

**L1（2–10 文件、一个模块、有行为变化）**：`sc-grill` → `sc-model`（增量）→ `sc-spec` → `sc-tdd` → `sc-review` → `sc-retro`。

**L2（跨模块/跨仓、架构、多角色）**：L1 全套，`sc-model` 走完整领域模型，加 `sc-tickets`。

**L3（超大、雾状、多会话、可并行）**：先 wayfinder 决策地图，再分阶段回到 L1/L2。

## 常见情况怎么用

**只有一个想法**：先 `super-code`，它只问一个问题（改个小东西 / 加或改功能 / 排查故障 / 复盘沉淀 / 不确定帮我判断），问完就停。

**已经明确要哪一步**：不要经过入口，直接调那个 `sc-*` skill。

**只有明确 bug、单文件改动**：直接改，跑 lint 和 focused tests。

**跨模块的需求**：`sc-classify` 判为 L2 后，必须走 `sc-spec` 和 `sc-tickets`——写不清做什么就拆不了票。

**项目没有 `CONTEXT.md`**：不需要先补。skill 在存在时读它，不存在就跳过。

**历史项目原来用别的流程**：不要保留兼容壳 skill。把旧调用映射到 `super-code`（路由入口）或直接映射到对应 `sc-*` skill，避免继续触发旧行为。

## 阶段门禁

- `sc-classify`：档位、理由和下一步说出来，用户可以纠正。
- `sc-grill`：会被猜出来的问题都问过一遍；确认后才进入下一阶段。
- `sc-spec`：写清做什么、不做什么、怎么验证；状态 draft 待确认。
- `sc-tickets`：每张票可独立验证，边界清楚。
- `sc-tdd`：实现按测试驱动写入，冲突未默认覆盖。
- `sc-review` / `sc-audit`：严重问题闭环或明确阻塞。
- `sc-retro` / `sc-learn`：只沉淀已确认的结论。

## 最小口诀

不知道从哪开始 → `super-code`。  
要澄清 → `sc-grill`。  
要建模 → `sc-model`。  
要写清做什么 → `sc-spec`。  
要拆票 → `sc-tickets`。  
要实现 → `sc-tdd`。  
要审查 → `sc-review`，要深挖 → `sc-audit`。  
要收尾 → `sc-retro`，要沉淀 → `sc-learn`。
