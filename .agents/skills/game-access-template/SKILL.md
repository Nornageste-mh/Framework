---
name: game-access-template
description: 使用中文游戏无障碍模组模板开始、继续或审查读屏与键盘项目，按当前引擎和阶段读取规范与参考；仅适用于用户选择本模板的工作。
---

# Codex 游戏无障碍模板入口

以本技能文件所在位置向上三级定位模板根目录。先读 [AGENTS.md](../../../AGENTS.md)，再读中文主规范及精简的项目总入口，从模块索引只读取本轮相关正文；总入口只放指引、近期修改和下一步，详细资料分模块维护。用户现有选择与授权持续有效，普通项目命令从已确认根目录运行。

按当前目标读取一个阶段，不全量装入所有参考：

- 项目开始或继续：[开始](../../../skills/start/SKILL.md)。
- 确认引擎、版本与已有实现：[调查](../../../skills/game-recon/SKILL.md)。
- 最小入口及正常启动证据：[加载](../../../skills/inject/SKILL.md)。
- Tolk、Prism、原生或外部输出：[语音](../../../skills/speech/SKILL.md)。
- 名称、焦点与键盘操作：[界面](../../../skills/screen-text/SKILL.md)。
- 当前可知对象和新鲜数据：[扫描](../../../skills/scanner/SKILL.md)。
- 原生移动、取消与恢复：[自动行走](../../../skills/autowalk/SKILL.md)。

出现对应任务时直接读取专题，不要求用户反复说明通用要求：

- 图片文字、CG、动画及指认图：[图片口述](../game-audio-description/SKILL.md)。
- 键帽、手柄图标与原生操作栏：[操作提示](../game-control-hints/SKILL.md)。
- 人物／物品／地点身份及上下文称名：[证据术语库](../game-context-glossary/SKILL.md)。

用户明确提出独立帮助、无障碍设置、音效试听或首次引导需求时，使用[可见无障碍面板技能](../game-accessible-panels/SKILL.md)先调查当前游戏UI／绘制／输入，再实现所需页面；该技能是可选能力，不因普通功能适配而自动增加整套UI。

在 [引擎索引](../../../references/README.zh-CN.md) 只取已确认家族的当前专题。Prism 可选，约束冲突以中文主规范为准；不依赖 Claude 命令、变量或专属工具。模板维护按整合记录续接，完成后更新同一执行状态。

