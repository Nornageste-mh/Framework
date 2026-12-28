# 脚本扩展器与社区框架：环境扫描

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 多来源与生命周期

spatial query、活动实体、当前目标、已揭露地图标记可互补。form／entity ID／RefNum 加版本与场景代次，使用时重新解析；**稳定 ID 不保证永不崩溃**，还需线程、同步与生命周期。

Creation 的当前 cell／attached grid 迭代按 SDK 锁约定，特殊飞行 actor 列表和 displayed objective 分别核实，不能自己猜锁。OpenMW nearby actors／items／doors／containers／activators 只覆盖实际活动区域。

Witcher 3 的 FindGameplayEntitiesInSphere 是否漏散落物和 map pin 按游戏核实；添加独立渠道不泄露未揭露目标。Cyberpunk attach／detach／dispose 登记须真实生命周期；原版 GetTargetParts 128 上限是案例版本信息，输出完整性与截断提示需验证。

RE 优先实际 manager／附近交互列表；Source 服务器 entity iterator／sphere 为**无障碍未测试**。

## 输出

分类后使用真实中文名称或经核实功能说明，门无显示名也可提供准确类型。交互点与 bounds 优于抖动质心，但调用需验证。每次读取位置／状态，单位校准，旧结果失效明确报告。详见 [扫描器指南](../../../docs/scanner-guide.zh-CN.md)。

