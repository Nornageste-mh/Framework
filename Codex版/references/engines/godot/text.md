# Godot：界面文本

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 控件、模型与事件

常见 Control 节点含 Label、RichTextLabel、Button、LineEdit、ItemList、Tree、TabContainer 与弹窗；自绘界面另查游戏模型。优先游戏当前索引、完整数据与 Viewport.gui_focus_changed，必要时连接 focus_entered。鼠标进入不能替代键盘焦点。

4.x gui_get_focus_owner、3.x 相应焦点接口按版本确认。多 Window 的独立 viewport 连接在原版为**未在发行游戏验证**。暂停状态需确保必要的事件与受控回调仍运行，不默认加入 _process 高频看门狗。原文逐帧生成状态串被事件／按键及获准低频检查替代。

Hook 只记录变化，文本在正确时机生成。_ready 后延后一帧是可测试的时机候选，不是所有数据完成的保证；字幕／打字机优先完整行 setter。

## 名称与输入

text 可能是翻译键，按真实自动翻译规则使用 tr／atr，RichTextLabel.get_parsed_text 的可用性按版本。值、状态、相关标签与 tooltip 只有真关联时组合，**删除清理节点名兜底**，也不把无名称保持沉默当作完成验收。

控制器模式、focus_mode 和禁用但有信息的项目使用明确范围与允许列表，避免改全局设置。_input、set_input_as_handled、parse_input_event／action_press／action_release 按原生 action 名和版本实现，只消费当前模组处理的键；所有退出释放自己按下的动作。

## AccessKit 裁决

原资料描述 Godot 4.5 实验支持及 accessibility_support、启动参数。设置关闭冲突的路线为**未验证**，Say the Spire 2 拦 WM_GETOBJECT 的案例不作为模板默认。优先完善 accessibility_name、真实键盘路径与原生读屏器输出；若确有冲突才在明确范围、可恢复且玩家知情条件下切换后端，不能 blanket 屏蔽 UI Automation。

