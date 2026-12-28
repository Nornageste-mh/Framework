# 中文游戏无障碍模组模板（DSH 版）

主要面向 DSH（DeepSeek Harness）与中国开发者，提供中文约束、七阶段工作流、四项专题技能、十二类引擎参考、Unity 代码样板和只读调查工具。内容、规则和来源与 Codex 版相同；本版按 DSH 的系统提示词、项目指令加载和技能目录机制改写入口，把 12 个技能统一放在项目 `.dsh/skills/` 中，供 DSH 的 `skill` 工具按名称加载。包含作者授权整理的 Game Access Kit 0.1.0 信息；来源与许可分别保留。

## 开始

将本目录内的全部内容复制到用户选择的项目根目录（使项目根直接包含 `AGENTS.md`、`docs/`、`.dsh/skills/` 等，不要把本目录作为目标项目下的子目录），再用 DSH 在项目根打开。DSH 按最近的 `.git` 祖先确定项目根，没有 `.git` 时以当前工作目录为根；因此不要只在父仓库子目录中直接打开本目录调试，否则 DSH 会使用父仓库根而发现不到 `.dsh/skills/`。DSH 会自动把根目录 [AGENTS.md](AGENTS.md) 作为项目指令加入上下文（同级 [CLAUDE.md](CLAUDE.md) 与其逐字一致，用于 DSH 去重及 Claude 兼容），并按 `.dsh/skills/` 生成会话技能目录。先按入口读[主规范](docs/project-rules.zh-CN.md)、[起步指南](docs/setup-guide.md) 与 [流程](docs/workflow.zh-CN.md)；任务匹配时用 DSH 的 `skill` 工具加载对应技能，不要只凭目录摘要推断技能正文。新项目从统一样板建立根目录 project_status.md；已有项目继续使用入口声明的唯一记录。

七个阶段技能（`start`、`game-recon`、`inject`、`speech`、`screen-text`、`scanner`、`autowalk`）、四个专题技能（`game-audio-description`、`game-control-hints`、`game-context-glossary`、`game-accessible-panels`）和兼容总路由 `game-access-template` 都在 `.dsh/skills/<name>/SKILL.md`。DSH 会把阶段和专题技能列入会话目录供模型按需加载；总路由标记 `disable-model-invocation: true`，只由用户 `/game-access-template` 显式调用，避免与具体技能重复加载和浪费上下文。完整复制后这些相对路径才成立；不必安装到个人技能目录，也不依赖 Codex 的本地技能自动发现或 Claude 命令。`CLAUDE.md` 与 `.claude-plugin/` 仅用于可选兼容，不是 DSH 的前置条件。

本目录中的 `docs/integration/` 保留原模板整合时的历史记录，其中提到 Codex 或旧 `.agents/skills` 路径是对原始模板和适配前的如实记载；当前 DSH 路径与入口变更见[DSH 版适配与版本拆分](docs/integration/dsh-adaptation-20261228.zh-CN.md)。

## 项目文档保持精简

`AGENTS.md` 只作项目指引；`project_status.md` 只放模块索引、近期修改、当前摘要和下一步。每个实际模块的来源、设计、代码入口、问题、失败路线和验证分别写进对应模块文档；共用契约只写一处，其余链接引用。详见[文档分工](docs/project-documentation.zh-CN.md)和[模块样板](templates/shared/module.md.template)。

## 已纳入的通用要求

真实游戏文本与状态、真实生命周期和无请求不扫描、从代码与日志核实原因、当前可知信息边界、语音与资源归属、按实际动作补帮助、个人环境隔离、公开默认与自定义分开、按版本和功能登记实机验收，均在[主规范](docs/project-rules.zh-CN.md)中默认生效。无需在每个新游戏里重复提出；轮询、玩法补偿、答案映射等特例仍需当前项目证据与授权。

三个按需专题技能由 DSH 技能目录直接发现，也会由模板／界面入口按任务接入（可用 `skill` 工具加载，或查看下列路径）：

- [图片与动画口述](.dsh/skills/game-audio-description/SKILL.md)：先查真实文字，逐图／帧核对，具体描述且不提前剧透，保存来源和复测索引。
- [原生按键与图标提示](.dsh/skills/game-control-hints/SKILL.md)：真实键帽、功能文字和动作许可同源，自动／重听／帮助一致，已有原生说明不重复补。
- [上下文证据术语库](.dsh/skills/game-context-glossary/SKILL.md)：一实体一资料，记录为什么是谁、当前是否可以称名，持续落盘以便交接。

每个技能附一份证据记录样板，实际有任务才复制到当前项目，不预建整套空资料。多人传递工程另按[本地档案](docs/local-profiles.zh-CN.md)管理；单人项目不要求复制别人身份或机器路径。

## 可选的独立帮助、设置、试听与引导

当用户提出这类具体需求时，使用[可见无障碍面板技能](.dsh/skills/game-accessible-panels/SKILL.md)。先调查目标游戏真正的UI框架、绘制与字体、焦点／输入和暂停机制，再选原生扩展、游戏内独立UI或已验证的宿主绘制方式。

技能涵盖屏幕与读屏共用交互模型、各模块真实独立开关、配置保存与恢复、独立帮助、音效试听和首次引导，并配按需参考与实施记录样板。用户请求整套而未细化时，基础方案包含独立帮助、模块开关、音效调节／试听、已新增快捷键配置及首次引导；可先让用户选择。每音效调节、辅助文字可见等定制只需描述功能，由技能落实原生UI／输入／生命周期。反应玩法主动评估听觉补偿，具体规则影响再按授权实施。它是能力技能，不是新的全项目强制约束，也不附某个游戏可以直接套用的UI代码、快捷键或预设文案。

## 按需资料

- [主规范](docs/project-rules.zh-CN.md)：冲突裁决、真实文本、输入、性能与验证。
- [引擎索引](references/README.zh-CN.md)：十二类六专题，共 72 份。
- [IL2CPP 逆向与排错](docs/il2cpp-reverse-engineering-guide.zh-CN.md)：Dumper、ISIL、AssetRipper、Ghidra 与 CDB 流程，含[工程经验分析](docs/integration/back-to-the-dawn-il2cpp.zh-CN.md)和[证据样板](templates/shared/il2cpp-evidence.md.template)。
- [原生工具与加载](docs/native-engine-modding-guide.zh-CN.md)、[原生 UI 与输入](docs/native-ui-input-guide.zh-CN.md)：整合天龙、古剑与轩辕剑的 Ghidra／调试器／资源工具、代理／ABI、GFx 结算、动作结果和 Helper；另有[原生规则](docs/engines/native-rules.zh-CN.md)、[18 项对照](docs/integration/three-native-projects.zh-CN.md)及[证据样板](templates/shared/native-evidence.md.template)。
- [语音选型](docs/speech/prism.zh-CN.md)：Tolk 保留，Prism 为不同可选实现；[Windows 直接语音](docs/speech/windows-native.zh-CN.md)按证据接入争渡／SAPI／NVDA，[重读缓冲区](docs/speech/replay-buffer.zh-CN.md)说明玩家重听的统一覆盖与临时优先项。
- [扫描](docs/scanner-guide.zh-CN.md) 与 [行走](docs/autowalk-guide.zh-CN.md)：当前数据、信息边界、取消和恢复。
- [部署清单](docs/deployment-manifest.zh-CN.md) 与 [工具说明](scripts/README.zh-CN.md)：构建不自动复制进游戏。
- [交互形态指南](docs/interaction-form-guide.zh-CN.md)、[Unity 实践经验](docs/practice-lessons-unity.zh-CN.md)、[跨引擎实践经验](docs/practice-lessons-cross-engine.zh-CN.md) 与[人机协作与证据纪律](docs/collaboration-guide.zh-CN.md)：旧框架整合后的原生交互、排错和协作参考。
- 项目过程样板：[可行性验证](templates/shared/feasibility.md.template)、[交互形态判定](templates/shared/interaction-form-check.md.template)、[测试问卷](templates/shared/test-questionnaire.md.template)与[玩家说明样板](templates/player-docs/README.zh-CN.md)。
- [本轮通用约束升级](docs/integration/general-constraints-upgrade-20261105.zh-CN.md)：新增规则、三个技能及模板维护边界。
- [整合分析与步骤](docs/integration/analysis-and-plan.zh-CN.md)、[执行记录](docs/integration/execution-status.zh-CN.md)、[来源授权](docs/integration/sources-and-authorization.zh-CN.md)、[旧 A11yFramework 整合](docs/integration/old-framework-integration.zh-CN.md)、[DSH 版适配与版本拆分](docs/integration/dsh-adaptation-20261228.zh-CN.md)。

## 检查

在本目录运行 `pwsh -NoProfile -File ./scripts/Test-TemplateIntegration.ps1`。该检查验证文档结构、脚本和离线样板；不代表游戏、加载器、读屏器或玩家任务已经通过实机验收。

当前离线检查分组与最新结果见[验证记录](docs/integration/verification-results.zh-CN.md)，历史轮次的原目录与移动副本结果也在其中保留。

模板维护记录与新游戏 project_status.md 各有用途；不要把本次模板检查结果复制为某个游戏的测试结论。
