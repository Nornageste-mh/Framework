# 虚幻引擎：界面文本

来源：Game Access Kit 0.1.0 的 Unreal 六专题，经授权中文整理。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [UE4SS 专有安全规则](../../../docs/engines/unreal-rules.zh-CN.md) 为准。案例和历史版本范围不等同于当前验证。

## 原生无障碍与焦点

先查 MenuReader、Accessib、Narrat、TextToSpeech、GetAccessibleText、GetAccessibleSummaryText 与 AnnounceAccessibleString。原资料称读取 getter 安全；本模板要求先验证对象、函数签名、调用线程与游戏分支，不能笼统保证。已有完整原生朗读时避免重复输出。

UMG 常见 UserWidget、WidgetTree、TextBlock、RichTextBlock、WidgetSwitcher、ListView／TileView；CommonUI 常见 CommonButtonBase、激活栈与 BP_OnHovered。具体名称来自当前转储，定制框架另查。

优先原生选择索引与数据模型，再使用已经证明会触发的焦点事件。原文 16 毫秒轮询、每个钩子都配轮询被中文规则替换：事件／按键触发优先，后台循环大于 300 毫秒且需授权。缺失事件先记录路径和证据，不默认补全场扫描。虚拟列表只在真实没有键盘模型时设计，并提供明确激活与返回。

## 调用与对象存活

FText 包装可能需要 get／ToString，属性可能是设计期占位；实际绑定与数据完成时机必须验证。RegisterHook 对原生、蓝图、委托和直接调用的覆盖随 UE4SS 构建核实，不能把原文的固定 pre/post 排名当作保证。

关闭控件仍可能存活；显示需结合页面栈、祖先、WidgetSwitcher 活动页与 viewport。IsValid、pcall、路径重新查找和快照均不是原生内存安全保证。不能任意扫描后调用 ProcessEvent，不能保留未经生命周期验证的 UObject 跨场景。

原文每 tick 按路径重找也可能昂贵或取得失效对象。使用中文专有规则的受控生命周期、稳定身份、失效缓存、游戏线程、有界读取与熔断；原生访问违例不能由 Lua try/catch 恢复。未证明安全的 ABI 调用先停用，不能靠首次崩溃“学习”。

