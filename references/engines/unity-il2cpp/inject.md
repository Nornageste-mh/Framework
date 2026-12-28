# Unity IL2CPP：加载与注入

来源：Game Access Kit 0.1.0 同名引擎专题，经授权中文整理。原版版本范围与案例是历史依据，选型前须核对具体发行版。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 路线选择

按游戏社区、精确 Unity／元数据版本及发行包实际支持选择 MelonLoader 或 BepInEx 6。原版默认 MelonLoader 0.7.3，称其适用于较新元数据；又称 BepInEx 6.0.0-pre.2 支持范围较旧，Unity 6 需 be.755 等开发构建。这些数字是原版记录，不能作为当前保证，也不强制选择任一加载器。

MelonLoader 常见为 version.dll、MelonLoader/Il2CppAssemblies、Mods、UserLibs、Latest.log。首次代理生成可能联网且耗时数分钟，须先告知并核实包的离线／缓存机制；控制台设置与自动 Harmony 属性处理以版本验证。

BepInEx 常见为 winhttp.dll、doorstop_config.ini、dotnet 运行时、BepInEx/interop／cache／plugins。入口是 BasePlugin.Load；补丁显式安装并逐项隔离。机器生成的 interop 与 cache 不默认打包给玩家。

## 回调与可靠性

若确实需要 Unity 回调，可注册一个带 IntPtr 构造函数的 IL2CPP 类型，建立自己拥有的持久宿主。类型注册在进程期通常不可撤销，不在热重载中重复注册。不要为了文本读取默认加每帧全扫描。

优先业务事件、依赖注入生命周期、名称解析的代理访问；必要时才用原始运行时 API 或原生 detour。原文把轮询列为“成员改名不受影响”，实际轮询也会依赖字段和类型，不能作为更新兼容保证。原生地址应运行时解析；硬编码 RVA 明确绑定版本。

## 验证与故障

本机工程的补充流程见 [IL2CPP 逆向与排错指南](../../../docs/il2cpp-reverse-engineering-guide.zh-CN.md)，[案例分析](../../../docs/integration/back-to-the-dawn-il2cpp.zh-CN.md)独立于原技能来源。

- 本次唯一日志标记来自 Load 或受控回调，并记录加载路径、游戏构建和 DLL 指纹。加载器列出名称只是一层证据。
- 很小或空的函数可能被内联、折叠到同一地址；先检查调用点、重复地址和可覆盖长度，避免影响其他函数。
- 同址方法保留所有别名并核对实际实例类型；短尾跳／短函数还需检查实际指令与 detour 能力，不把后缀补丁当作必然安全。优先已证明的专属调用者或就绪事件。
- 传给原生侧的托管委托须保持强引用，直到原生侧注销完成。
- 委托签名、值类型布局和封送能力按当前 SDK 检查；CallbackContext 在一个版本注册失败不代表所有输入接口均失败。失败不能跳过后宣称输入就绪，也不默认挂低层状态函数。
- 字段与属性变化可在 JIT 阶段抛 MissingFieldException，甚至早于自己的 try/catch；用当前游戏生成的代理编译。
- 部署不由构建后事件触发；共享代理、运行时和加载器均纳入 [部署清单](../../../docs/deployment-manifest.zh-CN.md)。
- 代理与 Unity 库的生成日志／哈希绑定同一游戏和加载器。崩溃可用 CDB／WinDbg 分析匹配转储；卡死必要时做限时只读现场，核对原生控制链。实际调试／WER 配置另按现场授权，不能从案例继承。
