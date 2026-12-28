# RPG Maker、网页与视觉小说：界面文本

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。不同子引擎分别验证，不把整个分类当作同一运行时。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 各子类型的语义入口

MV／MZ 可查 Window_Selectable.select、Window_Command、Window_Message.startMessage、gameMessage.allText、convertEscapeCharacters、Window_Help.setText。覆盖而未调用基类的输入网格或第三方窗口另找真实方法，不能以一个钩子声称全界面覆盖。

RGSS 的 index=／select、game_temp.message_text／game_message 因版本和 fan game 改变；Bitmap.draw_text 只用有界侦察定位来源，不默认全局朗读每次绘制。

Ren'Py 优先现有自朗读与 imagebutton 的 alt；必要时捕获 say／choice。预测屏幕期间不执行模组动作，不能触发 keymap 副作用。图像文字用经验证的中文转录表。

DOM 修复名称、角色、状态、Tab 顺序与真正拥有 click 的元素；decorative wrapper 可去无意义链接，但不删除有效导航。MutationObserver 与真实模型事件优先，后台 backstop 按通用约束。TyranoScript 可查消息层与含角色名的 backlog。

## 时机与焦点

先证明当前项目／页面的稳定身份与状态，再播完整文案。原文每帧索引轮询只作历史路线，不成为默认。浏览器程序 focus 与读屏器浏览光标不同，必要时提供状态通知；不能靠 live region 弥补无法键盘操作的控件。

图标／颜色／人物变量按真实解析器展开，不播原始控制码。子页面与打开它的宿主分配同一播报所有者，避免双读。触发行动由明确确认键完成，焦点移动不执行。

