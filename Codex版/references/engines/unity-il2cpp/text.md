# Unity IL2CPP：界面文本

来源：Game Access Kit 0.1.0 同名引擎专题，经授权中文整理。原版版本范围与案例是历史依据，选型前须核对具体发行版。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 原生焦点与完整字符串

先查游戏的控制器选择管理器、selectedIdx setter、共享光标或面板管理器。确需键盘适配时将明确按键送入已验证的原生控制路径，不能无条件强制全游戏进入手柄模式。优先字幕、通知、对话 presenter 接收到的完整本地化字符串，再读 UI。

uGUI 可在 SetSelectedGameObject 等选择事件后读取。原文的逐帧轮询、沿用最后目标被中文模板裁决替换：事件优先；过渡空值暂等待新状态，不播旧目标。多个来源按当前页面和时间戳取证，不能将旧回调／旧高亮当作当前真相。

UI Toolkit 原版有一个案例：根据真实面板生命周期读取 TextElement.text，结合 resolvedStyle.display、visibility 和 visible。GetInterfaces 在某些代理类型上失败，可用经验证的类型表，不能推断所有版本都失败。

## 代理注意事项

- 代理包装的类型检查可能需要 TryCast／Cast；原文“is T 永远为假”过于绝对，须区分托管类型和原生对象实际类型。
- GetType 可能只反映包装类型，必要时使用 GetIl2CppType 核实真实子类。
- 泛型查找在部分版本／类型上失败，可试非泛型 Il2CppType.Of 与逐项 TryCast；集合按其实际接口使用 Count／get_Item 或可验证枚举，不能假定全部支持 IEnumerable。
- getter 可能执行游戏逻辑；字段也不自动保证安全、无副作用或跨版本有效。只有核实布局、所有权和数据完成时机后才读 backing field。
- 文本身份、可见性、列表复用和返回焦点遵循 [Mono 界面原则](../unity-mono/text.md)，不继承其旧版或已裁决默认。

## 本机项目补充：动态窗口与就绪

依据 [BackToTheDawnAccessibilityMod](../../../docs/integration/back-to-the-dawn-il2cpp.zh-CN.md)，预制体空列表与样例文本可能在运行时替换，同一个窗口可能在首次显示、复用列表和父窗口返回时走不同入口。用资源、ISIL／原生调用与活动实例建立“写入 → 就绪 → 当前值”链，不能只挂创建或建列表一次。

Pointer／GetInstanceID 结合 owner、活动状态与本轮代数，列表重建重新核对成员；不将指针跨销毁当作稳定身份。一次性延后任务在关闭、切场景或玩家已经导航后取消，不能用固定等待掩盖未知时序。

自动初始焦点、返回信息与动作结果排队，玩家主动浏览才打断；返回后同一选择不一定再次产生事件，按已验证就绪入口重新读取当前项。完整流程见 [专题指南](../../../docs/il2cpp-reverse-engineering-guide.zh-CN.md)。
