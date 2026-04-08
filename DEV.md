# AI 编程 SDD（规范驱动开发）速览

用**文档约定驱动研发**：先定需求与设计文档，再按文档写代码与测试，最后更新全局全景资产。本仓库的约定写在 `skills/work_*/SKILL.md`（及 `skills/agent_browser`）里，AI 应按各 Skill 的**必传项、产出路径、模板**执行。

**文档根目录**：`.docs/`（与源码分离）。**需求目录**：`.docs/records/<current_requirement_id>/`。**全局资产目录**：`.docs/overview/`（`work_init`、`work_prd`、`work_doc` 等与全景、接口、规范相关的路径均以此为准）。

**需求标识 `current_requirement_id`**：**推荐示例** `REQ-YYYYMMDD-XXX`（如 `REQ-20260408-001`）；**允许用户自定义**任意非空字符串，只要可作为 `.docs/records/<id>/` 的**单层目录名**（勿含 `/`、`\`、`..` 等路径字符）。开需求时先说明 **ID + 需求名称**，再调用对应 Skill。

---

## 在 Cursor / Trae 中挂载本仓库 Skills（软链接）

将本仓库的 `skills` 目录链到编辑器用户配置下，Agent 才能像内置 Skill 一样加载（路径以你本机为准，将 `REPO_ROOT` 换成仓库根目录的**绝对路径**）。

**Cursor**（常见为 `~/.cursor/skills` 下放各 Skill 子目录）：

```bash
# 若 ~/.cursor/skills 已存在且非链接，请先备份后删除或改名，再执行
ln -sfn "REPO_ROOT/skills" ~/.cursor/skills
```

**Trae**（同理挂到 `~/.trae/` 下用于 Skills 的目录，与 Trae 实际读取路径一致即可；若官方文档指定子目录名，将最后一级改为该名）：

```bash
ln -sfn "REPO_ROOT/skills" ~/.trae/skills
```

之后本仓库内 `skills/work_prd`、`skills/work_doc` 等子目录中的 `SKILL.md` 会与编辑器约定的 Skill 布局一致。多项目共存时可为不同仓库链不同名字（例如 `~/.cursor/skills-dev-work`），再在工具配置里指定扫描路径——以你所用版本的 Cursor/Trae 文档为准。

---

## 一、Skill 与产出物（与 `SKILL.md` 中 `name` / `description` 一致）

下列 **Skill 标识** 与各文件首行 YAML `name:` 字段一致；**产出路径** 与对应 `SKILL.md` 正文一致。

| 顺序 | Skill（`name`） | `description`（Skill 原文摘要） | 主要产出（相对项目根） |
|------|-----------------|--------------------------------|-------------------------|
| 0 | `work_init` | 项目初始化（新建/旧项目补全全景图），生成或补全产品/技术全景图、接口文档、迭代记录等 | `.docs/overview/产品全景图.md`、`技术全景图.md`、`接口文档.md`、`迭代记录日志.md`、`编程规范.md` |
| 1 | `work_prd` | PRD 生成：从已确认需求输出可落地 PRD | `.docs/records/<id>/PRD.md`；可选输入同目录 `BRD.md`；必参考 `.docs/overview/产品全景图.md` |
| 2 | `work_doc` | 技术方案设计：基于 PRD 输出架构、模块、数据结构、API、异常等 | `.docs/records/<id>/技术方案.md`；必读 `.docs/overview/` 下技术全景图、产品全景图、**接口文档.md**、**迭代记录日志.md** |
| 3 | `work_dev_plan` | 编程规划：基于技术方案输出可执行规划（Skill 描述中含规划与代码，实际编码由 `work_dev_code` 承担） | `.docs/records/<id>/编程规划.md` |
| 4 | `work_dev_code` | 代码生成：按编程规划增量写业务代码，**不写测试代码**，写入项目文件 | 业务/核心代码（路径由规划与项目结构决定）；必传 `.docs/overview/编程规范.md` |
| 5 | `work_test_plan` | 测试用例文档：基于编程规划 + Git Diff，覆盖正常/边界/异常 | `.docs/records/<id>/测试用例.md`；必传同目录 `编程规划.md`、`技术方案.md`、**`PRD.md`** |
| 6 | `work_test_code` | 测试代码：基于已评审测试用例等生成单测/集成测试并写入仓库 | 测试源码；必传 `测试用例.md`、`编程规划.md`、`技术方案.md`、`.docs/overview/技术全景图.md`、`编程规范.md` |
| 7 | `work_cr` | 代码质量审查：按模板输出报告（质量/逻辑/安全/风格） | `.docs/records/<id>/代码审查报告.md`；模板见 `skills/work_cr/templates/` |
| 8 | `work_overview` | 迭代结束后增量更新产品全景图、技术全景图、历史迭代记录 | `.docs/overview/产品全景图.md`、`技术全景图.md`、`迭代记录日志.md`；输入需求侧文档为 **`PRD.md`**（与 `work_prd` 一致） |
| — | `agent_browser`（目录名 `agent_browser`，YAML `name: agent-browser`） | 浏览器自动化 CLI，按需用于抓页/填表/截图 | 无固定 `.docs` 产出 |

表中 `<id>` 即 `current_requirement_id`。

---

## 二、各阶段结束标准（与 Skill 约束对齐）

- **`work_init`**：`overview` 下上述文件已生成；**`编程规范.md` 存在**（否则 `work_dev_code` / `work_test_code` 会拒执行）。
- **`work_prd`**：`PRD.md` 符合 `skills/work_prd/templates/PRD模板.md`；你确认定稿后再做 `work_doc`。
- **`work_doc`**：`技术方案.md` 符合 `skills/work_doc/templates/技术方案模板.md`，含 Skill 要求的 Mermaid 等；你确认可指导开发。
- **`work_dev_plan`**：`编程规划.md` 与《技术方案》一致；你确认可开工。
- **`work_dev_code`**：增量代码已写入且与《编程规划》一致；工程可构建/运行（按项目自行验证）。
- **`work_test_plan`**：`测试用例.md` 符合模板；与本次 Git 变更范围一致；你确认可作为 `work_test_code` 依据。
- **`work_test_code`**：测试已写入且**执行通过**后再进入 `work_cr`。
- **`work_cr`**：`代码审查报告.md` 完整；**严重问题**（Skill 模板中与安全/核心逻辑相关的「必须改」项，常口语称「高危」）已闭环或已修复并复测后再做 `work_overview`。
- **`work_overview`**：三份全景/日志为增量更新，且迭代记录可追溯到 `<id>` 与 `.docs/records/<id>/`。

---

## 三、理想自动化形态（当前未实现）

自 **`work_dev_plan` → … → `work_overview`** 可由编排器按顺序调用，闸门建议：**必传文件齐全** → **测试全绿** → **评审无未处理高危** → 再更新全景。现阶段仍在对话中**按阶段手动选用对应 Skill**。

---

## 四、最小操作口诀

1. 无文档 → `work_init`。  
2. 新需求 → 报 **`current_requirement_id` + 名称** → `work_prd` → `work_doc`。  
3. 开发闭环 → `work_dev_plan` → `work_dev_code` → `work_test_plan` → `work_test_code` → `work_cr` → `work_overview`。  
4. 编辑器侧：用上文 **软链接** 挂载 `skills`，对话时说明当前阶段与需求 ID，便于 AI 打开对应 `SKILL.md`。
