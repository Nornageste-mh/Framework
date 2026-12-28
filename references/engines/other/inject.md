# 其他与混合运行时：加载

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 各路线

Minecraft Java 按目标 loader／游戏版本用 Fabric 或 NeoForge＋Mixin，不强制某一个更简单；Slay the Spire 可用 ModTheSpire／SpirePatch，捆绑 JVM 和签名核实。无 loader 的 javaagent 需明确启动参数控制与可恢复配置。

HashLink bytecode patch／hdll 在原版无无障碍案例；hlbc 与 crashlink 的实际写回能力按工具版本验证。HL/C 原生构建没有同样字节码路径。Flash／AIR 修改 swf 的签名检查为**逐游戏未测试**，授权及恢复先确认，不给保护绕过步骤。

UE1／2 的额外 u 包／mutator／ini 入口、Source SDK 单人 campaign 为**未测试**。活跃在线 Valve 游戏采用允许的官方状态接口，不注入。

## 混合与外部

proxy 仍须真实导入、KnownDLLs、同名冲突三项检查。原版 Vulkan implicit layer 可能影响所有程序，模板不加入全局安装默认；若单独设计，应明确 enable gate、程序身份及恢复，不仅比较 basename。

包装程序就绪信号不能以代码“字节多样度”代替授权和 ABI 证据，不整合保护解密操作。外部 log／stdout 从当前会话边界读取，不能回放整个历史日志；本地 game API 的实际字段与授权范围确认，OCR 字体质量为**未测试**，不承诺实时菜单覆盖。

## 验证

自己入口或外部明确读到已知值后记录唯一标记，模块加载不等于补丁命中。JVM native library 的 classloader 所有权需协调，不无条件禁用游戏自己的库加载。只分发合法代码／补丁器，当前版本备份与恢复见 [部署清单](../../../docs/deployment-manifest.zh-CN.md)。

