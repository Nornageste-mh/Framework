# 其他与混合运行时：自动行走

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 原版研究线索

UE1／2 的路径、reachability、latent move 与玩家 pawn 兼容在原版为**未测试**；Source SDK 的 NPC graph／navigator 驱动玩家为**未测试**。Minecraft 的原生／社区 bot 路线没有原版无障碍整合证据，方向声不等于自动移动。

Haxe／Flash／AIR／其他 JVM／混合产品没有原版可验证路线；外部 API 提供状态不证明可行走控制，也不能断言所有外部工具永远只能直线提示。没有可证明路线时本阶段标未验证或不适用。

## 独立研究的边界

先原生路径和 mover，再考虑基于真实已知通行数据的规划；不传送、不写位置、不自动拓宽搜索。立即释放输入，菜单／对话／加载不续走，卡住报告真实失败而不是到达。

这不是快速补丁；需要完整目标、取消、恢复与玩家测试才承诺能力。参见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

