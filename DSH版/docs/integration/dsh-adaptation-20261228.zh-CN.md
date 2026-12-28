# DSH 版适配与版本拆分记录

日期：2026-12-28。目标是把同一套中文游戏无障碍模组模板拆成两个独立版本：DSH（DeepSeek Harness）版供 DSH 使用，Codex 版供 Codex／GPT 使用。两版都保留主约束、七个阶段技能、四个专题技能、总路由技能、十二类引擎参考、Unity 与项目样板、调查脚本、Game Access Kit 来源说明和原始许可，不把一版入口的假设强加给另一版。

## 拆分边界

- DSH 版按 DSH 的系统提示词、项目指令加载、技能目录与 `skill` 工具改写入口。
- Codex 版保持原有 `AGENTS.md`、`.agents/skills/`、`skills/` 与 Codex 本地发现方式，供 GPT／Codex 继续使用；只补充通用的按需读取、路径解析与格式清晰度说明，DSH 专用说明不进入 Codex 版。
- 两个版本分别可独立复制和运行离线检查；各自目录内的链接不指向另一版本，跨版本关系只在仓库根说明。

## DSH 机制依据

依据本机 DSH NEXT 2.0.29-next 安装包内的 `@deepseek-ai/dsh-agent-instructions`、`@deepseek-ai/dsh-skill-filesystem` 与 `@deepseek-ai/dsh-tool-skill` 文档和源码：

- 项目指令默认从项目根到当前目录加载 `AGENTS.md` 与 `CLAUDE.md`；内容相同的候选只渲染一次。因此 DSH 版的根 `AGENTS.md` 是真正主入口，`CLAUDE.md` 与其逐字一致，既保留 Claude 兼容含义，也避免 DSH 重复注入两套提示。
- DSH 技能发现扫描 `<projectRoot>/.dsh/skills`（优先级 100）与 `<projectRoot>/.agents/skills`（优先级 200），只识别直接子级的 `<name>/SKILL.md` 或 `<name>.md`，不扫描嵌套目录，也不扫描原模板的阶段根 `skills/`。
- 模型在首次请求前获得技能目录；任务匹配时调用 `skill` 工具并传入精确名称，取得完整 `<skill_content>` 后再行动。用户输入 `/name` 显式调用时，DSH 直接把该技能注入当前步骤，模型不应重复加载。

## 入口与技能调整

- 删除本版临时使用的 `DEEPSEEK.md`，以 DSH 会自动加载的 [AGENTS.md](../../AGENTS.md) 作为唯一主入口；[CLAUDE.md](../../CLAUDE.md) 与它同文。入口明确说明 `skill` 工具、精确技能名、`/name` 防重复加载及 `.dsh/skills` 位置。
- 原 `skills/` 的七个阶段技能和原 `.agents/skills/` 的四个专题技能及总路由迁入 `.dsh/skills/`，共十二个直接子目录；技能正文、来源标注、证据记录样板和 Codex 兼容元数据一并保留。阶段技能因目录深一层，其相对 Markdown 链接同步调整；原本跨 `.agents/skills` 的链接改为 `.dsh/skills` 内的对应技能。
- `game-access-template` 改为 DSH 用户显式总路由：保留全部技能索引与来源说明，但设置 `disable-model-invocation: true`，只由用户 `/game-access-template` 调用，不进入模型自动目录，避免与阶段／专题技能重复加载、浪费上下文；`start` 技能的项目建立步骤同步改为复制 DSH 入口（`AGENTS.md`，同级 `CLAUDE.md` 同文）和 `.dsh/skills/`，不改变原流程含义。
- 按 DeepSeek／DSH 的阅读习惯压缩入口：根 `AGENTS.md` 从约 6.4 KB 收紧至约 5.8 KB，去掉模型无需在项目内承担的跨版本说明与重复技能名清单；保留完整约束与全部路径，并明确“正文项目路径按项目根、技能内相对资源按技能目录”的解析规则，减少误解和重复读取。
- 双模型复核后的分工：GPT／Codex 版保持原阶段清单、显式路径与本地技能发现，补充“只读当前阶段／专题、不全量装入参考”和两级路径解析，发挥 GPT 对结构化指令和明确边界的执行力；DeepSeek／DSH 版保持简短中文直述、动作条件和清晰范围，隐藏不参与自动路由的总路由技能，降低重复前缀与误路由成本。两版规则含义、来源与许可一致。
- 文档、引擎参考、样板、脚本说明与 `.csproj.template` 排除项统一改用 `.dsh/skills` 并排除 `.dsh/**`；历史整合文档中的失效相对链接指向当前技能根，来源账本仍保留原件的 `skills/...` 路径作为哈希身份，检查脚本负责映射到 `.dsh/skills/...`。
- 虚幻入口样板改为 `templates/unreal/AGENTS.md`：复制为新项目根 `AGENTS.md` 后由 DSH 自动加载，专题任务用 `skill` 工具按名称加载；不再保留临时的 `DEEPSEEK.md` 入口。
- `.gitignore` 不忽略 `.dsh/skills`，继续保留原 Codex 忽略项作兼容。

## 内容与许可保留

- 通用约束仍唯一维护在[中文主规范](../project-rules.zh-CN.md)，两版正文含义一致。
- Game Access Kit 0.1.0 的授权整理说明、85 件来源记录、许可边界与旧 A11yFramework 的署名保留；详见[来源与授权](sources-and-authorization.zh-CN.md)和[许可说明](../../LICENSE.zh-CN.md)。
- 其余历史整合记录保留原貌；其中提到 Codex 或原目录结构的内容是当时事实记录，DSH 当前目录与读取方式以本记录和根入口为准。
- 本版只做入口、技能发现与打包结构适配，不新增游戏专用代码、不改运行时行为，也不把任何游戏实机结果写成已验证。

## 离线检查

在 DSH 版目录运行 `pwsh -NoProfile -File ./scripts/Test-TemplateIntegration.ps1`。脚本现在检查 `AGENTS.md` 与 `CLAUDE.md` 同文、`.dsh/skills` 恰有十二个技能且无旧技能根、总路由仅用户显式调用，验证技能头部（允许合法的可选调用字段）、85 件来源映射、文档链接、PowerShell／XML／JSON、探测与部署样板、C# 宿主编译等既有离线边界。2026-12-28 复跑 14 组全部通过，最终本地链接数见[验证记录](verification-results.zh-CN.md)；另用 DSH NEXT 2.0.29-next 安装包内的 YAML 解析器与技能头部规则复核全部 `SKILL.md`，阶段／专题模型可调用、总路由用户可调用且不进入模型目录。实际执行范围、未执行的 DSH 会话与实机限制见[验证记录](verification-results.zh-CN.md)。
