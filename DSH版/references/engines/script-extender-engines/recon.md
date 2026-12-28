# 脚本扩展器与社区框架：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 子引擎与来源

Creation 的 SkyrimSE／Fallout4／Starfield、esm／esp／esl、bsa／ba2（BTDX）、pex 和 SKSE／F4SE／SFSE 提供线索。真实程序版本＋扩展器日志＋CommonLib runtime 同核对；Address Library 的 ID 与构建相配。原版标 CommonLibSSE-NG 为 MIT、部分 libxse／FO4 分支为 GPL 3，Champollion 为 LGPL 3，具体分支必须核实。

Oblivion Remastered 的 UE5＋Bethesda 数据混合路径，在原版无障碍拆分为**未验证**；世界用 OBSE64、菜单用 UE4SS 仅候选，不仅因文件并存就证明完整架构。

OpenMW 查 openmw 程序、配置和日志；经典 Morrowind／MWSE 区分。先评估 [Project Hortator](https://github.com/LordLuceus/project-hortator)（GPL 3）是否已有功能。源码和精确 Lua API 取代猜地址。

Witcher 3 查 bin/x64 与 x64_dx12、UTF-16 scripts、redswf 和程序版本；wrap/add 注解可用性按构建。REDkit 的 editor.map、WolvenKit 与 JPEXS 是工具候选，地址表绑定具体版本。Cyberpunk 查 archive、r6/scripts、red4ext 与真实构建；RED4ext.SDK／RedLib 原版标 MIT，WolvenKit 标 GPL 3。

REFramework 的 dinput8 和目录只证明可能装过框架；RE 引擎由游戏自身证据确认。Source 的 vpk＋gameinfo.txt、Source 2 的 gameinfo.gi 与 VScript／Metamod 为原版**研究路线**，没有其所分析无障碍案例。全部架构读 PE，不继承“当前均 x64”的绝对结论。

## 原案例

Skyrim Access、StarfieldAccess、WitcherAccess 在原文仅具名，不能作为本次公开源码证据。
[f4access](https://git.alex19ep.me/alex19EP/f4access)（GPL 3 加模组／链接例外）、[CyberAccess](https://git.alex19ep.me/alex19EP/CyberAccess)（MIT）、[Hortator](https://github.com/LordLuceus/project-hortator)、[SF6Access](https://github.com/Ali-Bueno/sf6Access)（未见许可）、[Cyberpunk-Access](https://github.com/DarkAlireza/Cyberpunk-Access)（未见许可）分别可研究 alias 路线、未知构建语音、引擎 fork、托管框架与纯脚本菜单。许可按当前仓库再核实。

