# 中文游戏无障碍模组模板：DSH 版与 Codex 版

本仓库并列提供两个独立、可分别复制和离线检查的版本。两版保留同一套主约束、七阶段流程、四个专题技能、总路由技能、十二类引擎参考、Unity 与项目样板、调查脚本、来源说明和许可；只按目标平台的系统提示词、指令加载和技能发现方式维护入口，不要把两版入口混用。

## 版本选择

- `DSH版/`：面向 DSH（DeepSeek Harness）与 DeepSeek 模型，供 DSH 打开项目使用。DSH 自动加载项目根 `AGENTS.md`（同级 `CLAUDE.md` 与其逐字一致以便去重并兼容 Claude），扫描项目根 `.dsh/skills/`：11 个阶段／专题技能进入模型目录，任务匹配时由 `skill` 工具按精确名称加载；总路由 `game-access-template` 仅供用户 `/game-access-template` 显式调用，避免模型重复路由。入口与文档中的读取顺序、技能工具和路径均按 DSH 机制改写；请从 [DSH 版 README](DSH版/README.md) 和 [DSH 版主入口](DSH版/AGENTS.md) 开始。
- `Codex版/`：面向 Codex 与 GPT，保持原模板布局与入口。根 `AGENTS.md` 为 Codex 主入口，`.agents/skills/` 保留 5 个本地可发现入口，`skills/` 保留 7 个阶段技能，`CLAUDE.md` 与 `.claude-plugin/` 仅作可选兼容；请从 [Codex 版 README](Codex版/README.md) 和 [Codex 版主入口](Codex版/AGENTS.md) 开始。当前不另拆 GPT 与 DeepSeek 两个 Codex 版本：平台与模型已经分别对应 Codex／GPT 和 DSH／DeepSeek，重复拆分会增加同步成本；只有未来让 DeepSeek 在 Codex 中运行或让 GPT 在 DSH 中运行时，才需要再按模型拆提示层。

## 使用前的目录约定

把选中的版本文件夹内的全部内容复制到目标项目根目录，使项目根直接包含 `AGENTS.md`、`docs/`、对应技能根（DSH 版为 `.dsh/skills/`，Codex 版为 `.agents/skills/` 与 `skills/`）、`references/`、`scripts/` 和 `templates/`；不要把版本文件夹本身作为项目根下的一个子目录再打开。

DSH 按最近的 `.git` 祖先目录确定项目根（没有 `.git` 时以当前工作目录为根），只扫描项目根的 `.dsh/skills/` 与 `.agents/skills/`。因此在本仓库内调试模板时，不要只在 DSH 中直接打开 `DSH版/` 子目录：父仓库根会遮蔽子目录的技能目录。请先复制到独立项目或独立测试目录再打开。

## 检查

在各自版本目录中运行完整离线检查：

```powershell
pwsh -NoProfile -File .\DSH版\scripts\Test-TemplateIntegration.ps1
pwsh -NoProfile -File .\Codex版\scripts\Test-TemplateIntegration.ps1
```

检查覆盖文档与技能结构、来源记录映射、本地链接、脚本语法、离线宿主替身编译与行为、部署恢复边界等；不代表真实游戏、加载器、读屏器、音频或玩家任务已通过实机验收。

## 来源与许可

两版保留相同来源与许可边界。根目录 [LICENSE.zh-CN.md](LICENSE.zh-CN.md) 与两版各自目录的许可文件一致；Game Access Kit 0.1.0 授权整理与旧 A11yFramework 署名见各版 `docs/integration/`。DSH 版的具体入口、技能根和去重适配见 [DSH 版适配与版本拆分](DSH版/docs/integration/dsh-adaptation-20261228.zh-CN.md)。各版本内的历史整合记录保留当时事实；其中对 Codex 或旧目录结构的描述不代表 DSH 当前入口。
