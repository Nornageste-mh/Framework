# Unity Mono：自动行走

来源：Game Access Kit 0.1.0，对应 `references/engines/unity-mono/` 专题，经授权中文整理。原案例只说明曾采用的方法；当前游戏仍须验证。冲突以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 先找原生移动

优先游戏点击移动、编队或原生 AI 指令，再考虑适配角色控制器或原生物理移动接口。原资料提到给玩家临时添加 NavMeshAgent；不能默认直接更新 transform 或绕开碰撞、交互和体力规则。

UnityEngine.AI 自 Unity 5.5 起常见；先验证当前游戏存在可用 NavMesh、代理类型与 NPC 路径。原资料的离线烘焙案例涉及更多几何与许可工作，不作为模板默认能力，也不能据此重建玩家尚未知的路线。

## 路径与目标

NavMesh.SamplePosition、CalculatePath、NavMeshPath.corners 与 PathComplete／PathPartial／PathInvalid 提供候选。使用实际角色的 agent type、区域与查询过滤设置。SamplePosition 的 4～10 米原经验可能选到错误楼层，不是固定默认。目标应为可交互边界或游戏指定站位。

原文的 0.3～0.5 秒重算只是案例；实际后台频率须遵守授权与测量规则。长路径返回部分路径不能自动归因节点池大小或直接增大搜索上限。仅在证明局部路径仍可行、玩家授权且阶段状态明确时安排后续段。

## 执行与取消

原生输入／物理的 FixedUpdate 调度，只适用于已证明需要该回调的连续控制，不是放宽扫描轮询规则。相机方向、死区与控制模式按游戏适配。到达优先使用原生交互／到达状态，距离回退必须同时检查高度、障碍和目标有效性。

手动输入、取消、场景变化、目标失效、卡住、路径失败、退出均立即进入受控停止并恢复原状态。不能设置一段固定时间忽略玩家输入。临时组件只删除自己创建的对象。

A* Pathfinding Project 的 AstarPath／Seeker 与设备级移动，以及从 IL2CPP 二维案例迁移的碰撞网格路线，在原 Mono 资料中为**未测试**，不能宣称 Mono 通用可用。完整流程见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

