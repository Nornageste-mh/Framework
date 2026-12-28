# 脚本扩展器与社区框架：自动行走

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 各引擎候选

Creation 的 quest alias＋travel package，在 Papyrus 内控制 AI 状态；原版 native SetAIDriven／EvaluatePackage 在 fade 的崩溃是案例。Starfield 的 global 桥与 Actor.PathToReference 同样需当前构建证据。保存原状态，不将 AI 释放过程机械写死。

OpenMW nearby.findPath 返回 Success／PartialPath／StartPolygonNotFound 等，self.controls 的轴量按实际 API；Partial 不报到达。Witcher 3 的 move order 与水下体积路线分别验证，原版状态 1／2／3 表示失败／成功／计算中，只能在确认对应函数版本后使用。

Cyberpunk AINavigationSystem.CalculatePathForCharacter 与相机相对输入 detour 可研究，真实输入立即取消，保留负重／蹲跑与碰撞。

RE 的借 NPC 导航面只证明原版只读查询与相机引导，**玩家自动行走未验证**，不控制 NPC。Source／Source 2 的 NextBot／nav 玩家路线整体**未测试**。

## 取消与范围

AI package 可能吞正常输入；可用经批准的当前前台原始输入边沿监测，但不能新增未授权高频后台扫描。所有 stop 恢复控制权与状态。到达优先原生结果；楼层、攀爬、梯子、水域是独立范围，不绕过原规则。见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

