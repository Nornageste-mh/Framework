# Lua、Python、Squirrel 等脚本引擎：环境扫描

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。UE4SS、WitcherScript、GDScript 与模拟器脚本另见各自分类；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 来源与预算

脚本实体／单位／房间集合、原生 spatial query 优先，精确名字来自实际脚本。global dump 有深度、数量、循环与隐私边界，仅侦察；沙箱不允许时不换上下文规避限制。

定义加载时分类和 spawn／activate／destroy 事件可建立注册表，自己分组不修改游戏类别行为。inactive 不提前成为玩家可操作目标。snapshot 与分片队列有代次与过期状态，后台按通用授权／频率，不借分片变成无约束每帧扫。

## 名称与可知范围

未知类型用经核实的中文功能说明和诊断，不播原型／class 标识。ID／handle 必须具有效期，读取时刷新真实名称、位置、状态；失效明确告知。

forest／ore field 可按业务实体聚合，不能掩盖不同资源／路径。visibility、fog 与 object discovery 优先精细状态，“区域已知”不等于每对象可见或可交互，参见 [扫描器指南](../../../docs/scanner-guide.zh-CN.md)。

