# Godot：加载

来源：Game Access Kit 0.1.0 的 Godot 专题，经授权中文整理。适用 API 按精确主次版本核对；原版推测和未验证部分仍保留。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 原生接口优先

先用游戏自己的模组系统。GDScript 与 C# 入口不同；不能默认 Harmony 可修补 GDScript。

Godot Mod Loader 的 3.x／4.x 分支可提供脚本扩展／hook。原版 self-setup 使用 `--script addons/mod_loader/mod_loader_setup.gd`，默认 pck-patch 改写 project.godot，另有 `--setup-create-override-cfg`。先核实实际版本、备份和启动模式，再选可恢复方案，不自动改游戏包。

## 原版未验证启动链

自行 override.cfg 添加 autoload，再用 ProjectSettings.load_resource_pack 加载模组包，为**未完整验证的无障碍路线**。res:// 松散文件是否可见依赖导出布局、工作目录和包内容。原版称 4.6+ 可关闭项目设置覆盖；依据实际 application/config/disable_project_settings_override 核实，不依赖版本号猜测。

GDPatch 的 winmm 代理与 gdpatch_mod.toml／mod.gd／patcher.lua 是早期候选；先做代理导入与冲突检查。不因安全软件告警直接建议关闭防护。

C# 已验证案例是游戏官方加载器＋Harmony：DLL、PCK 与 manifest、ModInitializer 以游戏 API 为准。手写 GDPC 头属于案例构建方式，不是所有游戏通用格式。

无官方 C# 加载器时：Mono.Cecil／MonoMod.Patcher 修改 GodotPlugins.Game.Main.InitializeFromGameProject、DOTNET_STARTUP_HOOKS 是否触发、override autoload 调 C# 暴露节点、3.x Mono 启动均为**未验证候选**。NativeAOT 没有可直接修改的 IL，不套用托管路线。不补写侵入式修改作为默认。

## 证明与限制

入口写模组自己的日志，含路径／程序集、Engine.get_version_info、时间与构建标记；“无崩溃”不证明加载成功。可选依赖解析器需早于首次类型解析，但仍要防 JIT 提前解析。

较新包可能被旧引擎拒绝。class_name、预加载脚本、autoload 顺序和 _ready 重入按具体 Mod Loader 核实；原文“自定义 class_name 一律不能用”并非所有项目通则，不与游戏缓存和名称冲突才可使用。override autoload 顺序在原版为**未验证**。

