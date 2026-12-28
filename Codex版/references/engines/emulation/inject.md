# 模拟器、移植与静态重编译：加载

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。主机版本、核心模式、游戏地区／修订／汉化分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 宿主接口

模拟器脚本优先其原生脚本 API：BizHawk emu.frameadvance／onframeend／memory domain，mGBA callbacks 与 read／keys，Mesen memory callback／getRomInfo／setInput，VBA LuaJIT。实际回调保证和菜单键盘可用性按选定版本验证。循环需要推进帧的宿主若漏推进可冻结。

N64Recomp 的 RECOMP_HOOK／RETURN／PATCH 与 native 模块、WiiCompiled 注册包装、HarbourMasters GameInteractor 都要区分“登记成功”和实际命中。静态绑定调用可能绕开函数表；先日志探针，不直接增加轮询掩盖失败。

开源 port／引擎 fork 按许可和已有事件接口最少修改。CMake 同名 target／C 头 this 参数的 shim 是原案例工程问题，不能默认所有 port 需要。

## 外部辅助进程

合法只读外部工具可用宿主明确 IPC。Dolphin MEM1／MEM2、RetroArch network commands、PCSX2／RPCS3 PINE 的启用、协议和范围分别核实。UDP 默认端口仅历史值；不开放外网，不调用 WRITE 命令作为读屏器步骤。

连续样本稳定仍不证明完整快照一致；要验证页面与地址。BizHawk ExternalTools .NET 路线在原版为**无障碍未测试**，不用其存在就承诺可用。

## 证明与状态

日志记录 ROM／disc 身份、宿主版本、脚本／模块版本与本次时间；语音是单独测试。core 的 interpreter／dynarec 回调覆盖可不同。savestate、run-ahead 与 rollback 要按宿主提交帧信号去重并重置状态，不能仅固定等几帧。

只分发自身合法代码与许可内容；恢复、位数和普通启动按通用约定。

