# Godot：侦察

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 识别、版本与语言

查同名 pck、程序尾部 GDPC 与包长度、godot.log、项目设置、引擎字符串和原生扩展。普通 DLL 不能单独证明 GDExtension。日志常在 APPDATA/Godot/app_userdata/项目/logs，也可能使用自定义目录；未找到日志不排除 Godot。

PCK 头包含包格式和引擎版本。原版记录格式 1 对应 3.x、2 对应 4.0～4.4、3 对应 4.5～4.6、4 对应 4.7；这是原版记录，按工具实际解析与引擎来源核对。项目的 .godot／.import、ctex／stex、gdextension／gdns／gdnlib 是辅助证据。

C# 路线查 data_程序集_windows_x86_64、GodotSharp.dll、hostfxr、runtimeconfig.json；原资料提及 4.5 起程序集可放入 PCK 后首次运行解出，因此没有旁置目录不证明 GDScript。3.x Mono 常含 Mono／Assemblies。C# 游戏可同时用 GDScript。无 CLR 头且导出 godotsharp_game_main_init 的 NativeAOT 候选仍须进一步验证。架构读 PE，不默认 x64。

原资料的脚本布局：3.x 可为 gd／gdc／gde，4.0～4.2 主要文本，4.3 起可为压缩 token。具体自定义版本另核实；加密内容没有合法密钥时记为不可读取，本方案不提供获取密钥路线。

## 接口与工具

优先官方 mods／Workshop、集成 ModLoaderStore／ModLoader、社区接口；存在 0Harmony.dll 只能提示可能支持 C# 模组。Godot 为 MIT，可用对应版本引擎源码和类参考核实。

原工具：[GDRE Tools](https://github.com/GDRETools/gdsdecomp)、[GodotPCKExplorer](https://github.com/DmitriySalnikov/GodotPCKExplorer)、[GodotPckTool](https://github.com/hhyyrylainen/GodotPckTool)、ILSpy（原版均标 MIT）；[Godot Mod Loader](https://github.com/GodotModding/godot-mod-loader)（CC0 1.0）；[GDPatch](https://github.com/GDPatch/GDPatch)（MIT，原版为早期 0.x）。源码恢复与全量反编译不提交、不打包。

## 原案例

[Say the Spire 2](https://github.com/bradjrenshaw/say-the-spire2)（未见许可）：Godot 4.5.1 定制版、官方 C# 模组、Harmony、Prism。
[Buckshot Roulette 原模组](https://github.com/Lethal-Lawnmower/BuckshotRoulette-Accessibility-Mod) 与 [分支](https://github.com/patricus3/BuckshotRoulette-Accessibility-Mod)（未见许可）：4.1.1、嵌入包、启动脚本、TTS 和焦点竞争。
[Buckshot Access](https://arctic-labs.com/buckshot-roulette-access)（闭源）：原资料仅由差异研究子类覆盖。
[Cassette Beasts](https://github.com/VIPPotato/CassetteBeasts-Accessibility-Mod)（未见许可，原版称暂停开发）：3.5.1 恢复与重打包；其中原游戏脚本不复制。

仅研究方法，复制代码另核实许可；不因案例关闭原生无障碍而照搬。

