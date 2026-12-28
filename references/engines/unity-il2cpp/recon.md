# Unity IL2CPP：侦察

来源：Game Access Kit 0.1.0 同名引擎专题，经授权中文整理。原版版本范围与案例是历史依据，选型前须核对具体发行版。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [Unity 专有规则](../../../docs/engines/unity-rules.zh-CN.md) 为准。

## 识别与版本

GameAssembly.dll、il2cpp_data/Metadata/global-metadata.dat 和 UnityPlayer 是重要组合证据；同时读取真实程序和库的 PE 架构。Managed 或 MonoBleedingEdge 的残留不能单独排除 IL2CPP，interop 目录也可能是旧加载器遗留。

元数据魔数通常为 AF 1B B1 FA，偏移 4 处为小端 int32 版本。不存在或不匹配时记录未知、可能迁移或包装；原资料没有验证解密路线，本模板不补写绕过方法。精确 Unity 版本另从 UnityPlayer、globalgamemanagers 或本次加载器日志确认。

| 原资料记录的元数据版本 | 原资料对应 Unity 范围 |
| --- | --- |
| 24.x／27.x | 2017.1～2020.1／2020.2～2021.1 |
| 29／29.1 | 2021.3／2022.1～2022.3.32 |
| 31 | 2022.3.33 起、2021.3.40 部分回移、6000.0～6000.2 |
| 35、38、39 | 6000.3；原文对 6000.4 继续使用 39 的判断为**推测** |
| 104～106／107、108 | 6000.5.0／6000.5.1 起与 6000.6 |

以上保留原版信息，不是本次确认的兼容矩阵。小数子版本通常不能仅从 int32 区分；必须结合实际工具输出。

## 代理、框架与工具

IL2CPP 将游戏逻辑编译为原生代码；代理提供类型签名而非原始 IL 方法体。加载器常携带独立现代 .NET 运行时，版本随包核实。游戏更新后重新生成并针对同一版本代理编译；名称也可能改变，不能保证名称永远稳定。

检查 TextMeshPro、UnityEngine.UI、VisualElement、Unity.InputSystem、Rewired、VContainer、Zenject、AIModule。AIModule 只说明 API 存在，**不证明游戏已烘焙可用 NavMesh**。记录混淆程度与原生回调。

原资料工具：MelonLoader（Apache 2.0）、BepInEx 6（LGPL 2.1）、Il2CppDumper（MIT）、Cpp2IL（MIT）、ilspycmd（MIT）、UnityPy、UnityExplorer（GPL 3）。原版称 Il2CppDumper 上限 31、Cpp2IL 发布版至 106／开发版至 108、BepInEx 某预发布版至 29；这些都需按当前选定版本复核。大 dump 用有界查询；图形检查器的键盘使用需另测。

## 本机项目补充：逆向过程

独立于上述 Game Access Kit 来源，追加 [BackToTheDawnAccessibilityMod 审阅](../../../docs/integration/back-to-the-dawn-il2cpp.zh-CN.md)的方法摘要。该工程联合使用 Il2CppDumper、Cpp2IL ISIL、ILSpy、Il2CppInspector、AssetRipper 与 Ghidra，并记录 Inspector 结构校验失败、恢复 IL 空桩和持久数据库复用。其版本与结果不作为新游戏的兼容保证。

按 [IL2CPP 逆向与排错指南](../../../docs/il2cpp-reverse-engineering-guide.zh-CN.md)选择当前问题需要的工具，记录不可变输入、每轮参数／日志、方法体抽查和失败路线。Ghidra 地址导入先确认 RVA／VA／文件偏移并保留同址别名；已有同版本数据库优先定向处理，不默认重新全量逆向。

## 原资料案例

[DigimonNOAccess](https://github.com/RealAmethyst/DigimonNOAccess)（未见许可证）：虚拟摇杆、NavMesh、按名称解析原生地址。
[FF1 Screen Reader](https://github.com/bladestorm360/FF1-Screen-Reader) 及同作者 FF2～FF5（未见许可证）：Ghidra 无界面分析、capstone、折叠函数、原生格子寻路。
[Guildrun Access](https://github.com/amerikrainian/guildrun-access)（未见许可证）：依赖注入注册表、宿主与模块。
[Football Manager 2026 Access](https://github.com/DnDeezNuts/Football-Manager-2026-Access)（GPL 3）：UI Toolkit、回环开发服务。
[I'm a Blind Human](https://github.com/ObjectInSpace/im-a-blind-human)（未见许可证）：原始 IL2CPP API、已解析文本接收点。
[BlindDuel](https://github.com/RealAmethyst/BlindDuel)（LGPL 3）：控制器焦点、原生事件。
[SnapAccess](https://github.com/Destranis/snapaccess)（MIT）：导航优先级、独立语音服务测试。
[Chicken Police](https://github.com/Berenion/Chicken-Police-Accessibility-Mod)（未见许可证）：属性 setter、受控探测与恢复。

许可为原资料标注，本次未逐库复核。研究方法与复制代码分别处理；用户对技能的授权不代替案例许可。
