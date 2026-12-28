# 模拟器、移植与静态重编译：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。主机版本、核心模式、游戏地区／修订／汉化分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 子类型与宿主

模拟器加载合法 ROM／光盘；反编译移植常为原生程序＋otr／o2r；N64Recomp 可有 nrm／rtz，WiiCompiled 可有 recomp.yml／MAP.txt；AGS、ScummVM、Quake／Doom 源码移植另按许可开发。原文“游戏永不变化”改为：ROM 地区、补丁、汉化与修订都可能不同，宿主／端口也会更新。

BizHawk 的 EmuHawk、Lua／ExternalTools，RetroArch 的 cores 与 cfg，Dolphin、VBA-ReRecording、mGBA、Mesen、PPSSPP WebSocket、PCSX2／RPCS3 PINE 各有接口和线程规则。Wii 的 MEM1／MEM2 与大小、端序是该平台线索，宿主映射地址需核实。

## 游戏身份

ROM hash 优于仅标题；DS 的 0x0C 游戏码＋0x1E 修订，GB 0x134 标题、GBA 0xAC 游戏码、PS1 SYSTEM.CNF／启动程序 hash，GC／Wii disc header 可作候选，偏移相对于正确镜像／内存域确认。port extractor 通过检查不意味着运行时无需确认实际资产版本。

未知游戏／修订有一次可感知说明后禁用对应读取，不能半猜地址。PE 架构读取的是宿主而非原主机；x86 成熟语音或外部进程可选，不自动要求 Prism。

## 工具与原案例

Data Crystal、RetroAchievements code notes、libretro 数据库、pret／zeldaret 提供地址线索，使用前核实来源许可和本次版本。月度 port 清单是动态搜索线索，不作为稳定支持证据。[无障碍 BizHawk 分支](https://github.com/Lethal-Lawnmower/BizHawk) 原版标 NOASSERTION，辅助技术情况须当前实测；[Dolphin Memory Engine](https://github.com/aldelaro5/dolphin-memory-engine) 原版标 MIT，AGS 标 Artistic 2。

[WiiCompiled 无障碍分支](https://github.com/Ali-Bueno/Wiicompiled)（GPL 3）、[Blind Starship](https://github.com/ohylli/blind-starship)（CC0）、[beetle-psx-libretro](https://github.com/buu420/beetle-psx-libretro)（GPL 2）＋[RetroArch 分支](https://github.com/buu420/RetroArch)（GPL 3）、[RH Fever](https://github.com/Molitvan/rh-fever-access)、[DragonWarriorAccess](https://github.com/GADeuvall2000/DragonWarriorAccess)、[Zelda1Access](https://github.com/GADeuvall2000/Zelda1Access)（后三者未见许可）、[GBA Fire Emblem](https://github.com/StanHash/GBA-Fire-Embem-for-Screen-Readers)（作者文件 CC0）、[AudioQuake](https://github.com/matatk/agrip)（GPL 2 或更高）可研究不同宿主路线。

不分发／链接 ROM、BIOS 或未经授权游戏数据；本地生成表也不自动允许公开发布。

