# 项目入口样板说明

复制模板根目录 `AGENTS.md` 到项目根目录作为 DSH 入口，并按游戏填写；同级 `CLAUDE.md` 保持与 `AGENTS.md` 逐字一致，便于 DSH 去重并兼容 Claude。DSH 会自动加载 `AGENTS.md`，并按 `.dsh/skills/` 的技能目录用 `skill` 工具加载当前阶段与专题。两种助手共同读 docs/project-rules.zh-CN.md、当前引擎约定和同一状态。

用户经验、游戏熟悉度、语言、读屏器、游戏与路径填写在 project_status.md。正文和操作说明中文，技术标识保留原形式。已有答案与授权不重复询问，Prism 为可选实现。

本文件由 Game Access Kit 0.1.0 的 CLAUDE.md 整理，不另保存一套与主模板冲突的规则；改写为 DSH 版入口时保留原始来源与内容边界。
