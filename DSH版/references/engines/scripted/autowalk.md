# Lua、Python、Squirrel 等脚本引擎：自动行走

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。UE4SS、WitcherScript、GDScript 与模拟器脚本另见各自分类；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 原生路线

查 path／findPath／navigator／moveTo／route／astar，区分真实实现与“not implemented” stub。原资料包括 Python 纯脚本、native navigator 的 preview／cost／commit、SDK fork 增补与异步 callback；每个都只证明对应案例。

只读 preview 可能仍有副作用，生成与清除恢复须验证。SDK fork 返回自己的缓冲，不写游戏路径缓存。异步请求带 ID、场景代次和取消标志，旧回答不得重新开始行走。

无暴露寻路的故事游戏借 AI package 的路线在原版为**未测试**，不直接改目标或玩家 AI 状态。

## 执行裁决

驱动真实游戏移动接口，保留手动输入取消。新路径未返回时不能无条件沿旧路线继续，先证明旧路仍有效，否则停下等待。

原文粗格重试／细化是候选算法，不自动扩大搜索或掩盖不可达；有上限、角色尺寸、楼层与可知范围。empty path 不必然到达，真实结果、交互和目标状态分别确认。

游戏线程查询，单一移动所有者取消与恢复；后台 timer 不能读游戏对象。障碍明确说明，不静默失败，见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

