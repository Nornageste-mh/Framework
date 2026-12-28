# GameMaker：环境扫描

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理；案例中的运行时与工具版本只作历史依据。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 分类与身份

with(parent)、instance_number／instance_find 可枚举父类及子类。object_get_name 只用于开发分类，**不能播报清理后的 obj_ 名**。核实继承链、特殊 boss／弹幕与排除集，不能以零计数推断没有目标。

交互点使用真实业务位置或 bbox 中心，不默认 sprite 原点。不可见碰撞体可能是有效出口，所以不能只用 visible；无 sprite 也不必然无交互。接口按钮、物品栏、纯触发器和装饰按当前场景语义过滤。

多个实例构成一个门时按实际交互实体合并；“同类型附近只留一个”可能错误合并不同门。稳定实例 ID 加房间代次，每次播报刷新，排序不能改变当前选择身份。

## 输出与未知

名称、类型、状态、方向和统一单位来自验证数据，不默认加 i of n。单位可为像素／格／已校准长度，不混称米。点选房间的左右排序与顶视距离排序分别验证。

YYC 的 UTMT 离线资产可帮助分类；YYToolkit CallBuiltin／GetInstanceMember 空间扫描在原资料为**未验证**。遵循 [扫描器指南](../../../docs/scanner-guide.zh-CN.md) 的范围、性能、可知与输入规则。

