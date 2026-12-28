# Unity Mono：侦察

来源：Game Access Kit 0.1.0，对应 `references/engines/unity-mono/` 专题，经授权中文整理。原案例只说明曾采用的方法；当前游戏仍须验证。冲突以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 判断运行时与版本

- 查找真实游戏程序、`<游戏>_Data`、`Managed` 与 UnityPlayer。2017.2 以后的常见布局包含 UnityPlayer.dll；更老版本可能将运行时嵌入程序。
- Managed 中含有效 IL 的游戏程序集，以及 mono-2.0-bdwgc.dll／mono.dll，支持 Mono 判断；GameAssembly.dll 与 il2cpp_data/Metadata/global-metadata.dat 指向 IL2CPP。只有目录名不够。
- app.info 常见为公司名、产品名两行，可用于核实日志目录和 MelonLoader 匹配条件。精确版本优先读取 globalgamemanagers、Player.log 或 UnityPlayer 版本资源。单一 UnityEngine.dll、TryGetComponent、FindObjectsByType 等只能提供年代提示。
- 原资料提及 Unity 6.8 实验 CoreCLR；这是原版的时间性信息，不能据此认定当前支持。既无有效 IL 又无典型 IL2CPP 文件时，暂记运行时未知。
- 枚举全部非系统程序集，不能只反编译 Assembly-CSharp。保留诱饵程序集、分拆模块与依赖的识别证据。
- 读取 PE Machine：0x14c 为 x86，0x8664 为 x64，其他值继续确认。Prism 原版发布资料面向 x64；x86 可评估现有 Tolk／匹配位数的 NVDA 库，不以升级位数解决兼容问题。

## 工具与取证

ilspycmd（MIT）可列出类型 `-l c`、查看指定类型 `-t`、导出工程 `-p -o`。BepInEx 5 为 LGPL 2.1，MelonLoader 为 Apache 2.0；具体发行包和依赖另行核对。dnSpyEx 为 GPL 3，图形界面的键盘可用性需实测。UnityExplorer（yukieiji 维护版，GPL 3）可辅助现场观察，但依赖鼠标的流程不能成为无障碍开发者的唯一途径。

## 原资料案例索引

| 案例 | 可研究的技术 | 原资料标注的许可 |
| --- | --- | --- |
| [Accessible Arena](https://github.com/JeanStiletto/AccessibleArena) | Prism、对象存活检测、分屏虚拟焦点与 EventSystem 联动 | GPL 3 |
| [JerianAccess](https://github.com/blindadventurer/jerian-access) | 宿主与模块分离、约两秒热更新、回环开发服务 | MIT |
| [Harkest Dungeon](https://github.com/amerikrainian/harkest-dungeon) | 原生库路径、独立逻辑测试、AudioMixer | 未见明确许可 |
| [Beholder](https://github.com/EarthboundPromoter/Beholder) | 一次性成员注册、逐项补丁隔离、缺失计数 | MIT |
| [Wasteland 2](https://github.com/Berenion/wasteland2-accessibility-mod) | 战争迷雾、网格墙、门与 NavMesh | 未见正式许可证；原说明允许使用 |
| [LethalAccess](https://github.com/GreenBeanGravy/LethalAccess-Dev) | 临时 NavMeshAgent、离线烘焙 | 未见明确许可 |
| [CitizenSpeaker](https://github.com/EarthboundPromoter/Citizen-Speaker) | PlayMaker 状态进入事件 | MIT |
| [Coffee Talk](https://github.com/ObjectInSpace/coffee-talk-access) | Unity 2018.4 x86、MelonLoader、手柄导航 | LGPL 3 或更高 |

这些仓库来自原技能，不代表本次重新核实了当前版本或许可证。可以研究思路；复制代码另查仓库许可。热更新服务、临时代理及离线烘焙是特定案例方案，不属于模板默认步骤。

