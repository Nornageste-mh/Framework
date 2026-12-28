# 虚幻引擎：加载与注入

来源：Game Access Kit 0.1.0 的 Unreal 六专题，经授权中文整理。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [UE4SS 专有安全规则](../../../docs/engines/unreal-rules.zh-CN.md) 为准。案例和历史版本范围不等同于当前验证。

## 路线

当前中文模板保留 UE4SS Lua 主体与小型原生语音模块。标准 Lua 没有 LuaJIT FFI；require 加载 luaopen_名称 模块须匹配宿主 ABI。已有 UE4SS C++ 路线可以使用，但绑定具体构建；不强制所有游戏采用相同加载器。

C++ 模组常为 Mods/名称/dlls/main.dll，start_mod、on_unreal_init、on_update 以当前 SDK 为准。无 UE4SS 的原生 ASI／SDK 路线在原版无已分析无障碍案例，为**未验证**。UE3 的 BakkesMod、unrealsdk 或 CodeRed＋ProcessEvent 同样为**未验证的无障碍路线**，先查官方／社区接口。

## 布局与证明

加载器应在真实 Shipping 程序对应的发行布局，不能仅放启动器旁。代理名称、平铺／ue4ss 子目录、mods.txt／enabled.txt、版本覆盖项均按实际包验证，不把 dwmapi.dll 视为任意版本通用。

Lua 的唯一日志标记证明 Lua 模组；原生模块在 require 成功后自己的标记证明原生层。再分别验证语音和游戏钩子。mods.txt 编码、BOM 和首项解析应按当前版本测试。

## 原生模块注意

- Lua 的主次版本、编译选项、位数与函数 ABI 必须匹配；扫描 Lua 5.4 字符串只能提供候选，不能证明完整兼容。
- 原资料用私有 Lua 副本处理未导出 lua_* 的宿主。这是版本敏感实现，不能保证任意副本与宿主状态安全互通；必须按宿主构建验证。
- Lua 入口及包装器调用按 UE4SS 线程要求调度；后台工作线程不能持有 Lua 状态或游戏对象。
- Scripts 作为模块搜索目录是原案例经验，仍核实 package.cpath 与实际版本；原生库以明确完整路径加载。
- C++ SDK 绑定、共享加载器与原生模块均有独立指纹与恢复清单，构建不自动部署。

