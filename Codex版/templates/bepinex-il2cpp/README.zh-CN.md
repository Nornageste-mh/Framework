# BepInEx IL2CPP 最小入口

这是 BasePlugin.Load 起点，不能混用 Mono 的 BaseUnityPlugin.Awake。精确 BepInEx、Il2CppInterop、运行时、代理、架构和游戏构建由当前日志确认；项目文件中的路径只是待填值。

复制 Main、项目文件、Mono 样板的 DebugLogger，以及实际需要的共享 Loc、SpeechQueue 与一种 ScreenReader。默认示例调用 Tolk；选择 Prism 时换为可选样板并把 Initialize 改成已核验库的绝对路径参数。只保留一种同名 ScreenReader，不能一起编译两个后端。

Load 中日志是入口探针，语音初始化异步，IsAvailable 起初可能为假；第一句已进入应用队列，玩家是否听到另行验证。当前最小文件没有装 Harmony 或注册 Unity 回调类型；确需时按 [IL2CPP 加载参考](../../references/engines/unity-il2cpp/inject.md) 添加最少部分。

只显式引用当前游戏实际使用的代理，不使用通配，核对生成文件非空并记录与 interop 运行时的版本／指纹配对，不打包 interop／cache／游戏 DLL。包装对象不直接用 `is`／`as` 判断派生控件类型，按当前 SDK 转换；原生方法回填数组使用当前 SDK 的 IL2CPP 数组类型或已验证缓冲区，细节见 [IL2CPP 专题指南](../../docs/il2cpp-reverse-engineering-guide.zh-CN.md)。卸载的生命周期和回调注销按实际 SDK 实现；引擎对象仅在允许线程访问。参考 [Unity 规则](../../docs/engines/unity-rules.zh-CN.md) 与 [工具说明](../../scripts/README.zh-CN.md)。

按 [IL2CPP 专题指南](../../docs/il2cpp-reverse-engineering-guide.zh-CN.md)将代理和 Unity 库绑定到游戏／加载器指纹；增加挂钩前检查地址别名、短函数、完整 ABI 与委托封送。用 [证据样板](../shared/il2cpp-evidence.md.template)留存本轮依据，不把 Dumper DummyDll 混入运行时引用。
