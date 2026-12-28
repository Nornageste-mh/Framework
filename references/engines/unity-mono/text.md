# Unity Mono：界面文本

来源：Game Access Kit 0.1.0，对应 `references/engines/unity-mono/` 专题，经授权中文整理。原案例只说明曾采用的方法；当前游戏仍须验证。冲突以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 获取焦点与语义

uGUI／TMP 优先使用实际选择变化、EventSystem.current.currentSelectedGameObject、页面模型和文本完成事件。原资料推荐 50～100 毫秒轮询；中文模板裁决为事件优先，新增后台轮询须按通用约定取得授权并大于 300 毫秒，结合日志测量。

名称来自本地化数据、真实关联的标签与功能角色。父子或同级文本只有证明关联后才能组合；**不清理 GameObject 名作为兜底名称**。无名称时记录缺口并用已核实的中文功能说明，不能编造。

## 特殊界面

- NGUI：层级激活不等于可见，需结合 alpha、UICamera.SetSelection／NotifyOnSelect 和当前页面状态。
- IMGUI：OnGUI 可因多个事件与重绘重复调用，没有通用持久控件树。找到真实键盘选择或业务数据，不能仅播报鼠标悬停。
- PlayMaker：Fsm.EnterState 能提供时机，但文本可能稍后赋值；证明数据完成后再读。
- UI Toolkit：UIDocument、uxml、rootVisualElement、focusController.focusedElement、resolvedStyle 是原资料的**未验证候选**，所分析 Mono 模组未提供实际验证案例。
- 控制器专用菜单：先确认游戏模式，再提供玩家可使用的映射；不要持续强行覆盖原导航配置。
- TMP SetText 的占位符与格式化可能延后，优先读完成的模型或验证后的 GetParsedText，不能朗读占位符。

## 可见性、身份与返回

结合页面栈、模态遮挡、Canvas、CanvasGroup、层级、透明度、矩形与缩放判断。原资料的 0.01～0.05 阈值属于案例经验，不能作为所有游戏的固定值。已关闭但尚存活的对象不能继续播报。

列表使用稳定数据身份与页面身份；滚动复用对象时不能只以 sibling index 或文字去重。相同名称可对应不同项目，状态变化和主动重读应重新生成当前文本。总数只有准确且有用时播报，默认不加索引。

原文建议每帧重新关闭 sendNavigationEvents；本模板不采用这一默认。只有已证明冲突、明确拥有修改权且能恢复时才临时调整，保留玩家原生导航链。

验收覆盖进入、移动焦点、禁用项、确认、返回与焦点恢复。主菜单完成不能代表设置、对话、物品及战斗完成。

