# Lua、Python、Squirrel 等脚本引擎：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。UE4SS、WitcherScript、GDScript 与模拟器脚本另见各自分类；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 脚本与运行时

lua／py／nut／love、VM DLL 与 traceback／PyRun／sq 字符串只作线索，需实际游戏脚本／加载入口证据。Civilization V 的 lua51_Win32、VI 的 Havok Script 导出、LÖVE 的 love／Lua 与 zip、Factorio 的官方 API 都按版本确认。

Python 的 PyInstaller／sys.frozen／MEIPASS、pythonXY 与 pygame 可帮助分类；Nuitka 编译也可能保留 Python runtime，不能仅因此一律归无可脚本化的原生路线。Squirrel 的 cnut、字符串宽度与沙箱能力单独核实。

运行时回读 Lua _VERSION＋jit、Python sys.version、Squirrel _version_／_charsize_；PE 架构来自真正宿主，不凭语言或游戏名默认。加密或未知字节码不补写绕过。

## 工具与原案例

[Lovely](https://github.com/ethangreen-dev/lovely-injector)、[Hell2Modding](https://github.com/SGG-Modding/Hell2Modding)（原版标 MIT）、Factorio 官方文档、unluac／luadec／pycdc／NutCracker 是候选工具；支持版本与许可各核实。Fabric／NeoForge／Mixin 的 Java 路线在其他分类。

[Civ V Access](https://github.com/rashadnaqeeb/Civ-V-Access)（MIT）：VM 代理、寻路 SDK 扩展。
[Hades2BlindAccessibility](https://github.com/erumi321/Hades2BlindAccessibility)、[HadesIIAccess](https://github.com/flat-arther/FlatArther-HadesIIAccess-Public) 及 Lirin111 兼容包（原版标 MIT）：共享加载器 Tolk、焦点接口。
[The Unseen Banner](https://github.com/aefren/the-unseen-banner)（自身 MIT）：日志桥与纹理 UI。
[Words of Power](https://github.com/EarthboundPromoter/Words-of-Power)／[后续项目](https://github.com/EarthboundPromoter/Words-of-Power-II)（原版标 MIT）：ctypes、每回合方向。
[Factorio Access](https://github.com/Factorio-Access/FactorioAccess)（MIT）：stdout、图结构界面。
[Blindfold](https://github.com/bradjrenshaw/blindfold)（未见许可）：LuaJIT、控制器焦点。
[Civ VI Integration](https://github.com/hamadatrichine/civ6-accessibility-lua-integration)（GPL 3）：可选 vendor 接口。
[Minecraft Access](https://github.com/minecraft-access/minecraft-access)（GPL 3）：JNI／Mixin，跨分类参考。

许可为原版记录，授权技能不代表所有案例可复制。

