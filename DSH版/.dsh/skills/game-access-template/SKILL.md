---
name: game-access-template
description: 兼容总路由：仅在用户显式调用 /game-access-template 或需要总览全部阶段与专题技能时使用；日常任务直接加载对应阶段或专题技能。
disable-model-invocation: true
---

# DSH 游戏无障碍模板总路由

本技能供用户显式查看模板全貌，不进入模型自动加载目录。以本技能文件所在位置向上三级定位模板根目录；需要执行具体任务时，按下列精确名称用 `skill` 工具加载对应技能，并先读根目录 [AGENTS.md](../../../AGENTS.md)、[中文主规范](../../../docs/project-rules.zh-CN.md)及精简的项目总入口。用户用 `/name` 显式调用其他技能时，DSH 已注入其正文，不要重复加载。

阶段技能：

- `start`：项目开始或继续，建立唯一总入口和当前模块；见[开始技能](../start/SKILL.md)。
- `game-recon`：确认引擎、版本、官方接口与已有实现；见[调查技能](../game-recon/SKILL.md)。
- `inject`：最小入口、分层加载与正常启动证据；见[加载技能](../inject/SKILL.md)。
- `speech`：Tolk、Prism、原生无障碍或外部语音输出；见[语音技能](../speech/SKILL.md)。
- `screen-text`：名称、焦点、原文与键盘操作；见[界面技能](../screen-text/SKILL.md)。
- `scanner`：当前可知对象、稳定身份与新鲜数据；见[扫描技能](../scanner/SKILL.md)。
- `autowalk`：原生移动、取消、失效与恢复控制；见[自动行走技能](../autowalk/SKILL.md)。

专题技能：

- `game-audio-description`：图片文字、CG、动画及指认图；见[图片口述技能](../game-audio-description/SKILL.md)。
- `game-control-hints`：键帽、手柄图标与原生操作栏；见[操作提示技能](../game-control-hints/SKILL.md)。
- `game-context-glossary`：人物／物品／地点身份及上下文称名；见[证据术语库技能](../game-context-glossary/SKILL.md)。
- `game-accessible-panels`：仅在用户提出独立帮助、无障碍设置、音效试听或首次引导需求时加载；先调查当前游戏UI／绘制／输入，再实现所需页面，见[可见无障碍面板技能](../game-accessible-panels/SKILL.md)。

在 [引擎索引](../../../references/README.zh-CN.md) 只取已确认家族的当前专题。Prism 可选，约束冲突以中文主规范为准；模板维护按整合记录续接，完成后更新同一执行状态。
