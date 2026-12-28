# 自定义原生引擎：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。方法依赖具体程序构建、ABI 与合法运行模式，不能作为任意 C／C++ 游戏通用保证。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 分类与正向证据

排除典型 Unity、虚幻、Godot、GameMaker、脚本／.NET 与现成扩展器后，仍需原生 PE、程序／资产格式、引擎资源或导出等正向证据。大型程序和“不像其他引擎”不足以单独裁决。内嵌 Lua／字节码不自动改变主引擎，可作为合法脚本入口候选。

FMOD、Wwise、CRIWARE、Bink、Havok、PhysX、Scaleform、Recast／Detour 是中间件线索，不唯一识别引擎。原版举 Frostbite 的 toc／sb／cas／cat／layout.toc／initfs，以及 Phyre 的 phyre 与 RYHP／PHYR。魔数与文件布局须按具体代验证。

PE 导入、导出、RTTI 与模块架构帮助找接口。bind／包装段只是线索，不保证一定 SteamStub；合法当前进程取证须遵守游戏与反作弊许可，不提供保护绕过。

## 构建身份与工具

每个支持的 Steam／GOG／渲染器变体分别保存 SHA-256、PE 时间／SizeOfImage 和真实 hook 字节。时间戳不是强身份，特征扫描可能多匹配；未知构建可感知地拒绝，不能猜地址。

原工具：Ghidra（Apache 2）、x64dbg（GPL 3）、Cheat Engine、pefile／capstone、Sigga（GPL 3）、ida-sigmaker、Detect It Easy／Dependencies（原版标 MIT）。使用前按具体发行核实许可与辅助技术路径；先查现有社区框架。

## 原案例

[FFXII Screen Reader](https://github.com/bladestorm360/FFXII-Screen-Reader)（未见许可／保留权利）：分阶段启动、字体 codec。
[Blind Soldier](https://github.com/buu420/blind-soldier)、[AccessXI](https://github.com/buu420/AccessXI)（未见许可）：多程序变体、社区框架＋指纹插件。
[Voice of the Old Republic](https://github.com/JeanStiletto/voice-of-the-old-republic)、[Persona 4 Golden Access](https://github.com/AquaRose7/Persona-4-Golden-Access)（GPL 3）：字节验证、快照研究。
[Blindest Dungeon](https://github.com/Vicorin/Blindest-Dungeon)（未见许可，Prism 另 MPL 2）：启动器、RTTI 与 vtable。
[Grimdark](https://github.com/ahicks92/grimdark)（zlib）：修饰后的导出名称。
[PvZA11y](https://github.com/CG8516/PvZA11y)（MIT）：外部进程路线；原版“只读又修改”表述有矛盾，具体写入行为另核实，不能称其为反作弊下安全通用后备。
作者私有 WitcherAccess 仅为来源中的提及，本次无法作为公开验证证据。

案例许可为原版记录，不能复制无许可代码。

## 中文原生工程经验补充

此段独立来自天龙、古剑与轩辕剑三个本地工程，非 Game Access Kit 原文。按[原生规则](../../../docs/engines/native-rules.zh-CN.md)和[工具流程](../../../docs/native-engine-modding-guide.zh-CN.md)建立程序／模块／生效资源指纹，再复用 Ghidra 数据库、字符串／函数／调用图索引；没有版本变化或明确缺口不重复全量逆向。

原生主程序、随附原生工具、托管工具与 UI 资源分别选择 Ghidra、ILSpy、已有资源工具和 FFDec；x32dbg／x64dbg 只回答当前线程／时序问题。工具依赖缺失先检查自身完整发行目录，实际输出路径先证明再运行，不默认让工具写进游戏。

函数导出数和完成标记绑定识别阶段、指纹及抽查质量，不等于源码恢复或全部功能可用。使用[原生证据样板](../../../templates/shared/native-evidence.md.template)记录输入、工具、失败条目与下一项最小证据；[分析与冲突裁决](../../../docs/integration/three-native-projects.zh-CN.md)保留原案例范围。
