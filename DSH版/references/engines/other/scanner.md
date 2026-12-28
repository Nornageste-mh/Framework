# 其他与混合运行时：扫描

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 实际业务列表

实体／actor／显示业务列表优先，渲染列表只作为经验证的辅助，不自动等同交互目标。Minecraft 的实体与 block／POI 分类是案例，其他 voxel 游戏不能照搬许可代码或类型表。

UE1／2 的 actor／dynamic／colliding／radius 迭代成本与支持按具体版本测量，整体**无障碍未测试**；Source SDK entity iterator 同样**未测试**。混合 guest 和 native 各自带 namespace＋区域代次的 ID，不能混同句柄。

外部官方 API 可能只有团队／观察状态，确认真实权限和玩家可知范围；缺列表就明确缩减能力，不编造世界对象。单位、目标新鲜度与名称遵循 [扫描器指南](../../../docs/scanner-guide.zh-CN.md)。

