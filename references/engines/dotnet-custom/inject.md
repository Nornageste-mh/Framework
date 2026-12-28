# 自定义 .NET 引擎：加载

来源：Game Access Kit 0.1.0 对应专题，经授权中文整理。XNA／FNA／MonoGame／自研引擎共享部分思路，不保证接口完全相同。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 已有加载器

优先官方 API／SMAPI／tModLoader／Everest，按其入口和包格式开发。共享 Harmony／MonoMod 版本服从宿主，不自动捆绑第二副本；加载器也不能保证每次游戏更新无需维护。

Framework 无加载器时，AppDomainManager 配置可为候选：在现有 exe.config 的 runtime 合并 assembly／type，不替换 binding redirects。固定身份与 AssemblyVersion 或同步更新配置；精确支持、信任配置与宿主行为须测试。它会修改配置，不能保证 Steam 验证仍保留。

现代 .NET 的 StartupHook.Initialize 与 DOTNET_STARTUP_HOOKS 可为候选；环境只作用到明确游戏启动进程，不写系统全局变量。runtimeconfig 的支持项以具体 runtime 官方文档核实，原文 STARTUP_HOOKS 写法不直接当作所有版本通则。单文件、裁剪、NativeAOT 和非标准 host 可能不支持。

## 后备与证明

托管启动器、Mono.Cecil／MonoMod 静态修改只在原生接口不足时评估，架构和框架匹配；只分发合法补丁器与自身代码，不分发修改游戏文件。恢复用当前版本 hash 清单，不用一次备份跨版本覆盖。

最小入口先写并 flush 自己的日志：时间、进程架构、CLR 版本、路径和构建标记，再证明原生游戏钩子。异常隔离不能捕获所有 CLR／原生崩溃。

游戏类补丁可能触发静态初始化，选择已证明数据就绪的时机；“Harmony 必定在补丁瞬间运行所有静态构造”是过度概括，应结合方法与实际执行路径。未知方案标未验证，见 [部署清单](../../../docs/deployment-manifest.zh-CN.md)。

