# 引擎参考索引

这 72 份文件是 Game Access Kit 0.1.0 的经授权中文整理与技术审校版，作者为 Pyrhame／Access Guild。中文主约束优先；版本、许可、案例与未验证范围保留为来源信息，不能当作本次游戏验证。指纹和原版验证标记见 [来源覆盖](../docs/integration/source-coverage.zh-CN.md)。

DSH 从项目根的 AGENTS.md 和唯一状态开始，并按需用 `skill` 工具加载 `.dsh/skills/` 中当前阶段与专题技能；只读当前引擎与当前专题。六专题为侦察 recon、加载 inject、语音 speech、界面 text、扫描 scanner、行走 autowalk；每一专题中的候选也须当前证据。Prism 可选，Tolk 保留。

- [Unity Mono](engines/unity-mono/recon.md)：完整 IL／Mono，另读 Unity 专有约束。
- [Unity IL2CPP](engines/unity-il2cpp/recon.md)：元数据与生成代理，另读 Unity 专有约束。
- [虚幻](engines/unreal/recon.md)：UE3／4／5，另读 UE4SS 安全规则。
- [Godot](engines/godot/recon.md)：GDScript／C#／NativeAOT 分流。
- [GameMaker](engines/gamemaker/recon.md)：VM 与 YYC 分流。
- [RPG Maker、网页、视觉小说](engines/rpgmaker-web-vn/recon.md)：RGSS／MV／MZ／DOM／Ren'Py。
- [自定义 .NET](engines/dotnet-custom/recon.md)：XNA／FNA／MonoGame／其他托管引擎。
- [自定义原生](engines/native-custom/recon.md)：构建指纹、原生接口与生命周期，另读[原生规则](../docs/engines/native-rules.zh-CN.md)、[工具流程](../docs/native-engine-modding-guide.zh-CN.md)与[UI／输入结算](../docs/native-ui-input-guide.zh-CN.md)。
- [脚本扩展器](engines/script-extender-engines/recon.md)：Creation／OpenMW／REDengine／RE／Source 候选。
- [模拟器与移植](engines/emulation/recon.md)：guest 与 host、ROM 修订、回滚帧。
- [脚本引擎](engines/scripted/recon.md)：Lua／Python／Squirrel 与合法沙箱输出。
- [其他和混合](engines/other/recon.md)：JVM／Haxe／Flash／旧虚幻／多运行时。

不要一次性读完全部参考。发现混合产品时分别记录两个运行时和 UI／世界的验证来源，不强行只选一个家族。
