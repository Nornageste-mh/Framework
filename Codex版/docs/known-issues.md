# 已知问题与兼容性线索

建立新项目时，按目标游戏的引擎、Unity 版本和加载器核对本表。下列记录是历史问题线索，**不是当前兼容性保证**；开始部署前还须核对目标版本的官方发布说明和本机运行日志。新增条目应写明受影响组件、版本、现象、证据日期和经验证的处理办法。

## Unity 与 MelonLoader

- **Unity 6000.2.2f1：** 历史记录中加载器初始化出现空引用并无法启动；可调查目标游戏是否适合 BepInEx 或其他版本。当前状态待重新验证。
- **Unity 2022.3.62f2：** 历史记录中 IL2CPP 初始化时崩溃，BepInEx 6 早期构建也出现崩溃；见 [MelonLoader 问题 #1063](https://github.com/LavaGang/MelonLoader/issues/1063)。
- **Unity 2022.3.58：** 曾发生 UnityDependencies 下载失败，相关依赖版本后续补入仓库；见 [MelonLoader 问题 #936](https://github.com/LavaGang/MelonLoader/issues/936)。
- **Unity 5.x 及更早：** 加载器适配随具体游戏变化，参见 `legacy-unity-modding.md`；不要只凭 Unity 主版本决定工具。

## Unity 与 BepInEx

- **Unity 6000+：** 旧版 BepInEx 5.x 的兼容性需要逐游戏核实；BepInEx 6 的具体构建与稳定性也应先从官方资料及实机日志确认。

## 引擎或游戏专有问题

目前没有可直接复用的通用条目。若目标游戏出现问题，记录游戏版本、加载器构建、原版／仅加载器／最小模组对照，以及恢复办法。

项目起步时如命中历史条目，将它作为调查方向写入 `project_status.md`；不能仅凭本表声称当前游戏无法开发。
