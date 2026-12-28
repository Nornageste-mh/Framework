# Godot：环境扫描

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

原资料没有 Godot 空间扫描器发行案例；以下整体为**实践未验证**，API 存在不等于功能已完成。

## 候选来源

先查 project.godot 的 autoload 与原生物品／生成列表。其次真实 scene 或 add_to_group 声明的组，经确认后 get_nodes_in_group。可借 node_added／node_removed 建立有界注册表，不每帧遍历整棵树。

附近物理候选包括 direct_space_state.intersect_shape、Area3D 重叠、intersect_ray；2D 候选为 TileMapLayer（原资料标 4.3+）／TileMap 使用格子与自定义数据。Godot 3 的 Spatial／KinematicBody／查询签名不同。所有名字和方法按具体版本核实。

## 契约与过滤

位置取 Node2D／Node3D.global_position 或 3.x global_transform.origin。玩家由实际管理器／组查找；活动相机的父级只作待核实候选。可见树、视锥、玩家可知状态、交互范围是不同条件，不能将离屏等同隐藏，也不能暴露剧情。

名称优先物品资源与 tr 本地化键；不播普通节点名或 @ 生成名。相对路标方向只有准确且与对象类型相结合时才有用，不能编造对象名称。稳定 ID 加场景代次，每次播报刷新。

真实 class_name 类型在正常载入后可识别，自定义重复类名会冲突。C# 有模型时直接用已验证模型／事件，不强制遍历节点。零结果同时检查组是否实际有人加入。详见 [扫描器指南](../../../docs/scanner-guide.zh-CN.md)。

