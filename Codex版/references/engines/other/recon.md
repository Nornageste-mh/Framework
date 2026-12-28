# 其他与混合运行时：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 分类顺序与签名

先找现有无障碍／模组接口，再由实际文件与二进制确认。SteamDB 的 FileDetectionRuleSets 是文件路径猜测，PCGamingWiki 是社区线索，均不能替代两个独立证据和精确构建。

JVM 查 Java runtime、jar／lwjgl 与宿主版本。HashLink 查 libhl、hdll、hlboot.dat 的 HLB＋版本；Lime／OpenFL 查 lime.hdll／ndll；Flash／AIR 查 captive runtime 和 swf。旧 UE 的 System、u／utx／uax／unr 与 ini；GoldSrc vgui、Source vphysics／bsppack、Source 2 gameinfo.gi 只作候选。

Coherent、CEF、Awesomium、Noesis 是 UI 中间件，不等于主引擎；同时记录 host 和 UI 两条来源、所有权与可见性。活动反作弊时只采用游戏明确允许的方式；外部进程不自动获得读写内存许可。架构读真正宿主，x86 保留 Tolk 等匹配后端。

## 工具与未验证范围

[Vineflower](https://github.com/Vineflower/vineflower)（Apache 2）、[Recaf](https://github.com/Col-E/Recaf)（MIT）、[Fabric Loader](https://github.com/FabricMC/fabric-loader)（Apache 2）、[ModTheSpire](https://github.com/kiooeht/ModTheSpire)（MIT）、[hlbc](https://github.com/Gui-Yom/hlbc)／[crashlink](https://github.com/N3rdL0rd/crashlink)（原版标 MIT）、[JPEXS](https://github.com/jindrapetrik/jpexs-decompiler)（GPL 3）、[Unreal-Library](https://github.com/EliotVU/Unreal-Library)（MIT）、[Source SDK](https://github.com/ValveSoftware/source-sdk-2013)（专用条款）各自核实支持与许可。Source 的免费分发条件不能仅凭本中文摘要当作法律全文。

原版没有 JVM 除 Minecraft／Slay the Spire、Haxe、Flash／AIR、UE1／2、Valve 的无障碍案例；这些方法为**实践未测试**，不能因工具存在视作完成。

## 原案例

[Minecraft Access](https://github.com/minecraft-access/minecraft-access)（GPL 3）、[Say the Spire](https://github.com/bradjrenshaw/say-the-spire)（未见许可）、[The Unseen Banner](https://github.com/aefren/the-unseen-banner)（原版此处标 NOASSERTION，与脚本分类标自身 MIT 有差异，复制前核实实际文件）、CFC2 Access（闭源 Patreon，仅原作者描述）、Toby Doom（模组许可未发布；[launcher](https://git.stormux.org/storm/toby-doom-launcher) 原版标 LGPL 3）提供有限案例。不能把闭源描述作为当前源码验证。

