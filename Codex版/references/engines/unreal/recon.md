# 虚幻引擎：侦察

来源：Game Access Kit 0.1.0 的 Unreal 六专题，经授权中文整理。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [UE4SS 专有安全规则](../../../docs/engines/unreal-rules.zh-CN.md) 为准。案例和历史版本范围不等同于当前验证。

## 目录、程序与版本

真实程序常为 Project/Binaries/Win64/Project-Win64-Shipping.exe，根目录程序可能只是启动器。体积可辅助判断，不能单独证明。Content/Paks 的 pak，或 utoc／ucas／sig，加 Engine 目录组成线索；IoStore 不单独证明 UE5。UE3 常见 Binaries、NameGame/CookedPC／CookedPCConsole、upk／u／tfc 和 Default*.ini。

版本优先真实程序中的 UE4+Release 等字符串，再结合本次 UE4SS 日志与资源格式。原资料以 pak v7／v11 对应两个 UE4 案例，但格式只能缩小范围；usmap 文件名也可能由工具命名。UE5 的大世界 FVector 双精度、CommonUI 提供旁证，不替代 ABI 核实。真实程序的 PE Machine 确认架构。

记录 SteamStub、Denuvo、反作弊和文件签名检查。它们对加载方式的影响按游戏核实；只在官方允许的离线／关闭反作弊模式工作。原资料提及第三方签名绕过，本模板不整合为操作步骤。

## 工具

[RE-UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)（MIT）、[Dumper-7](https://github.com/Encryqed/Dumper-7)（原资料未注明许可）、[CodeRed Generator](https://github.com/CodeRedModding/CodeRed-Generator)（MIT）、[repak](https://github.com/trumank/repak)（Apache 2.0）、[retoc](https://github.com/trumank/retoc)（MIT）、[UAssetGUI](https://github.com/atenfyr/UAssetGUI)（MIT）、[Unreal-Library](https://github.com/EliotVU/Unreal-Library)（MIT）。原资料称 UE4SS 覆盖 4.7～5.8，应核实所选构建及游戏分支；对象／头文件转储提供名称证据，不自动证明调用安全。

## 原资料案例

[KakarotAccess](https://github.com/Ali-Bueno/dbz-kakarot-access)（未见许可）：Lua＋原生模块、无反射菜单。
[Sparking Zero Access](https://github.com/AccessForge/SparkingZeroAccess)（未见许可）：快慢焦点循环；本模板不继承其高频默认。
[PalworldAccessibility](https://github.com/nordanc/PalworldAccessibility)（MIT，Tolk 另为 LGPL 3）：C++ 模组、CommonUI。
[The Quarry Access](https://github.com/Futyn-Maker/the_quarry_access)（MIT）：定制 UE 4.26、路线输入。
HogwartsAccess 的原案例：快照、哨兵、AIController 控制；[另一实验实现](https://github.com/diegomatos16/HogwartsAccess)（未见许可）不能混为同一版本。
[Rocket League Accessibility Mod](https://github.com/demon-of-fire/rocket-league-accessibility-mod)（未见许可）：外部 OCR，并非引擎注入。

许可与支持均为原版描述，复制前独立核对。

