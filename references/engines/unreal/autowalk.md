# 虚幻引擎：自动行走

来源：Game Access Kit 0.1.0 的 Unreal 六专题，经授权中文整理。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [UE4SS 专有安全规则](../../../docs/engines/unreal-rules.zh-CN.md) 为准。案例和历史版本范围不等同于当前验证。

## 原生路径与调用风险

原案例使用 NavigationSystem 的 Recast／Detour 和 AIController。先确认实际 RecastNavMesh、代理类型、过滤器与玩家导航数据。NavigationInvoker 的约 60 米经验不作为默认；新增生成器会改变工作量与世界状态，须单独证明必要性。

FindPathToLocationSynchronously、PathPoints、IsPartial、ProjectPointToNavigation 仅是候选 API。原文声称返回 FVector 的重载更安全并用“调用崩溃后熔断”；中文裁决要求先验证签名、out 参数布局、构建和线程，原生 abort 无法靠 Lua 熔断捕获。不能以一次崩溃作为正常探测。

部分路径不能直接报到达。投影要保留楼层、交互位置和玩家允许的区域；扩圈到几十米可能落到错误侧或楼层，不是自动修复。

## 控制与恢复

AIController possession 在原版有案例，但改变玩家控制权风险较大，先找游戏本身的移动接口。采用时完整保存并验证原控制器、pawn、速度和输入状态；spawn、unpossess、possess 或 MoveTo 任何阶段失败都须回滚，不能机械依固定销毁顺序破坏原控制器。

移动目标可用经验证 MoveToActor，静态目标用相应位置接口。实际路径、到达和交互状态决定成功，不靠数个距离 tick 代替业务结果。跳跃、攀爬、导航链接与剧情控制明确列入范围。

AddMovementInput 对标准 CharacterMovement 的路线在原资料为**未验证**；SendInput 成功的案例也不是所有游戏的保证。若选外部输入，必须绑定当前前台程序、及时释放按键并响应手动取消。所有退出恢复玩家控制，见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

