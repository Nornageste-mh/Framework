# Godot：自动行走

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

原版分析的 Godot 模组不需要连续移动；以下作为自动行走整体为**未验证**。无移动需求的游戏可标不适用。

## 路径候选

3D 的 NavigationServer3D.map_get_path／map_get_closest_point 与世界 navigation_map，2D 的对应服务器和 NavigationAgent，只在实际 navigation region 已存在时适用。Godot 3.5／更早 3.x 的 NavigationServer／Navigation 节点差异按版本核对。

原文提及 4.1 起几何解析和运行时烘焙；这是扩大项目的路线，先证明授权、可知范围、碰撞和性能，不自动加入。格子游戏优先原生 AStar2D／AStar3D／AStarGrid2D，3.x 的 AStar 名称另查。

选择图界面采用原生节点关系提供浏览与明确确认；原资料 Say the Spire 2 图导航不证明空间行走。自动推进不得越过需要玩家决策的选择。

## 移动与退出裁决

原生 action_press／release 或游戏移动器优先，保持碰撞、动画与游戏规则。鼠标运动／相机改变须有恢复与输入冲突检查。直接改 CharacterBody 速度跳过原生移动规则不作为模板默认；原文声称一定跳过碰撞也过于绝对，实际物理语义仍需验证。

目标、楼层、路径状态、卡住、手动输入、剧情／战斗切换均有独立处理，所有退出释放动作与恢复状态。实际到达优先原生交互结果，不能仅距离轮询证明成功。首次实机结果明确记录为当前游戏证据，见 [自动行走指南](../../../docs/autowalk-guide.zh-CN.md)。

