# 自定义 .NET 引擎：侦察

来源：Game Access Kit 0.1.0 对应专题，经授权中文整理。XNA／FNA／MonoGame／自研引擎共享部分思路，不保证接口完全相同。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 运行时与架构

.NET Framework 常有托管 PE／CLR 头、mscoree 和 exe.config；AssemblyName.GetAssemblyName 可帮助识别程序集，但失败不自动证明原生，存在包装、损坏与访问问题。现代 .NET 常为 apphost＋DLL＋runtimeconfig／deps，自包含带 coreclr／hostfxr／hostpolicy；单文件 bundle 另用支持工具读取。

NativeAOT 的导出／段只是线索，无 IL 时转原生路线。UnityPlayer 或 PCK＋GodotSharp 需归入对应引擎；残留文件不单独裁决。

AnyCPU 的 PE Machine 不等于实际进程位数，检查 CorFlags、启动宿主与运行日志。32BITREQUIRED／PREFERRED 的作用也因应用类型和宿主核实。XNA 4 常需 x86；FNA／MonoGame 可不同。Prism 原版不提供已支持的 x86 包，Tolk 等匹配方案保留。

## 框架、混淆与工具

Microsoft.Xna.Framework、xnb，FNA＋SDL／FNA3D／FAudio，MonoGame.Framework＋DesktopGL／WindowsDX 是线索；SDL2／SDL3 以实际文件和导入核实。相近 API 不意味着输入、渲染及可移植性相同。

混淆名称只作初步判断；名称清晰也不证明全程序集无混淆。原工具 ILSpy／ilspycmd（MIT）、dnSpyEx／归档 de4dot（GPL 3）、Mono.Cecil／dnlib／AsmResolver／Harmony／MonoMod（MIT）各有适用范围，不能宣称任意方法均可修补。不通过执行恢复程序集来做只读侦察。

先查官方 API、SMAPI、tModLoader、Everest 和社区加载器。

## 原资料案例

[Stardew Access](https://github.com/stardew-access/stardew-access)（GPL 3）：原生手柄焦点、NPC 寻路。
[Terraria Access](https://github.com/ChipsAhoiMcCoy/TerrariaAccess)（MIT）：MonoMod、手柄 UI、声音导航。
[Echopunks](https://github.com/amerikrainian/echopunks)（未见许可）：AppDomainManager、私有去混淆与名称映射。
[osuAccess](https://osu.heavenay.com/)（无公开源码）：许可允许时重建游戏的路线，维护成本独立评估。

案例许可为原版信息，复制前重核实；不提交游戏程序集／完整反编译。

