# Godot：语音

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 路线按版本选择

C# 可使用明确 cdecl、UTF-8、I1 的 P/Invoke，Tolk 或 Prism 分别核验。库部署到受控模组目录并绑定完整路径，不强制放游戏根目录。

原版提及 prismatoid 0.4.0（MPL 2.0）面向 .NET 8，内置 Prism 0.17.3；这是历史组合，不能与模板固定 0.18.2 ABI 混用。包目标与实际 runtimeconfig 均核实。

GDScript 的 Prism GDExtension 在原资料为**未在发行游戏验证**：0.18.2 包的 compatibility_minimum=4.5，旧版本重编译仍**未验证**。load_extension、LOAD_STATUS_OK、Engine.get_singleton("Prism") 与 extension_list.cfg 路线按实际包检查；先加载后解析扩展类。原版提出 Windows DLL 回退搜索路径，本模板使用明确打包路径，不依赖搜索回退。

绑定的 create_best／acquire_best、speak／output／braille／stop、功能与音频流随包版本核对；静态链接 Prism 的包仍可能需要 VC++ 运行库，安装说明仅列实际依赖。

## 老版本与原生 TTS

3.x GDNative 的 [godot-tts](https://github.com/lightsoutgames/godot-tts)（MIT）原版称作者停止维护、末次发布 2022 年；它可用 Tolk／SAPI／WinRT，Prism shim 替换为**未验证**。自写 GDNative 包装同样没有原资料验证案例。

DisplayServer.tts_speak（4.x）、3.6 的 OS.tts_speak 与 audio/general/text_to_speech 的启用差异按对应版本确认。原生 TTS 是独立语音路线，尊重玩家音量，不照抄“始终设为 100”；它不自动提供点显和玩家读屏器设置。

## 线程与冲突

GDExtension 对象遵守 Godot 线程要求；原生后端由单一所有者管理，不能混同两个线程规则。读屏器重启恢复、绑定自动恢复能力在原版为**未验证**。某 AVX-512 处理器三字节 UTF-8 损坏是原版**未证实假设**，先保存实际字节与环境，不能当作已知普遍缺陷。

AccessKit／原生朗读先评估；保留玩家可用的原生树，避免双重声音。通用 API 见 [Prism 参考](../../../.dsh/skills/speech/prism-api.md)。

