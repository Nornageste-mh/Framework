# Unity Mono：加载与注入

来源：Game Access Kit 0.1.0，对应 `references/engines/unity-mono/` 专题，经授权中文整理。原案例只说明曾采用的方法；当前游戏仍须验证。冲突以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 路线与最小探针

先查官方模组接口，例如 Oxygen Not Included 的 KMod、RimWorld 的 Verse.Mod；有成熟接口时优先使用。其次评估匹配游戏版本的 BepInEx Mono 或 MelonLoader。原资料的“默认 BepInEx”改为按证据选型，不能将 IL2CPP 包用于 Mono。

直接 Doorstop.Entrypoint.Start 路线在原资料中为**未验证**，未找到所分析模组的必要性证据。修改 Assembly-CSharp 的发布路线涉及原文件与维护成本，只有明确授权、可恢复且其他路线不足时才另行评估。

最小探针在 Awake／Start 写入唯一日志标记和版本；不在早期碰游戏静态对象。通过普通启动方式确认日志、加载路径、架构与当前 DLL 指纹，不能只以编译成功判断注入成功。

## BepInEx Mono

常见组件是与游戏位数匹配的 winhttp.dll、doorstop_config.ini、发行包中的 .doorstop_version 和 BepInEx 文件树。插件目录为 BepInEx/plugins，日志通常为 BepInEx/LogOutput.log。完整文件以选定版本的发行清单为准，不能照抄不同版本包。

入口使用 BaseUnityPlugin 和 Awake，BepInPlugin 的稳定 GUID 参与配置命名。隐藏控制台须使用实际版本支持的配置。某些裁剪游戏的 Unity 日志监听会崩溃，`[Logging] UnityLogListening=false` 是有日志证据时的排障选项。原案例中的 PreloaderEntrypointType=MonoBehaviour 用于 Awake 有记录而 Update 未执行的特定问题，不能作为全局默认。

## MelonLoader 与常见故障

常见组件包括 MelonLoader、version.dll、dobby.dll、Mods，日志为 MelonLoader/Latest.log；`--melonloader.hideconsole` 是否有效以所选版本为准。Harmony 属性的自动处理行为随加载器与版本核实，不能默认再调用或省略 PatchAll。

- PatchAll 的一个失败可能中止后续补丁；按真实签名逐个隔离安装，记录命中次数与失败项。
- 类型初始化器、过早静态访问和 JIT 内联会影响时机或补丁命中；寻找可靠包装方法或事件。
- 如加载器宿主在场景中被销毁，先证明生命周期问题，再使用 DontDestroyOnLoad 等受控宿主；Unity 对象应遵守 Unity 的销毁后空值语义，不能仅凭 ReferenceEquals。
- Steam 重启应用、旧 Mono 的 RegexOptions.Compiled／TLS 限制属于历史案例，须定位当前日志再处理。`LangVersion=latest` 不会补齐目标运行时缺失的 API。

## 部署裁决

编译不自动复制到游戏目录。部署只使用明确文件清单、现有文件指纹和版本备份；共享加载器不自动覆盖。退出、失效及卸载均记录恢复责任。参见 [部署清单](../../../docs/deployment-manifest.zh-CN.md)。

