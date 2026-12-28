# 游戏无障碍模组：可选 Claude 兼容入口

本模板当前以 Codex 与根目录 `AGENTS.md` 为主；本文件仅供未来使用 Claude 时兼容，Codex 不必依赖它。先读 `AGENTS.md` 及其指定的通用约束、唯一项目状态和已确认引擎规则；两种助手使用同一套中文规则，含经授权整理的 Game Access Kit 0.1.0 内容。

技能在 `skills/`，按项目开始、调查、加载、语音、文本、扫描和行走选择当前阶段。`${CLAUDE_PLUGIN_ROOT}` 仅用于插件模式，普通复制项目使用项目根目录；不要写死作者机器路径。

专题技能在 .agents/skills/：图片口述game-audio-description、原生操作提示game-control-hints、上下文术语库game-context-glossary。按任务读取各SKILL.md，与Codex共用证据、当前可知边界和主规范；不必复制技能到另一个个人目录。

用户提出独立帮助／设置／试听／首次引导需求后，可读取.agents/skills/game-accessible-panels/SKILL.md，先调查当前游戏UI与绘制再实施。该能力不要求所有项目自动创建完整面板。

Prism 是可选实现，不强制替换 Tolk。未知案例保持未验证。已有答案和授权不重复确认，仅在缺少必要信息或操作超出范围时使用当前环境可用的提问方式。

项目只有一个精简总入口，保留指引、模块索引、近期修改和下一步；所有模块的详细事实、来源、问题与验证分开文档，正文只维护一处并链接引用，见[文档分工](docs/project-documentation.zh-CN.md)。不另建竞争的项目总表。正文和沟通中文，代码标识、官方名称、命令和路径保持实际形式。
