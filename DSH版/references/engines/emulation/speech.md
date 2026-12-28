# 模拟器、移植与静态重编译：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。主机版本、核心模式、游戏地区／修订／汉化分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 绑定

native port 可动态／静态绑定 Tolk 或 Prism；不同 MinGW／MSVC 工具链先核 ABI 与导入库，必要时用完整路径导出解析。N64Recomp native 调用线程在原版为**未测试**，游戏数据与语音所有者分离。

stock BizHawk Lua 到 ExternalTool／socket 辅助进程为原版**无障碍未测试候选**。文本文件桥仅在可靠追加队列、单写入者、消息 ID 与截断恢复存在时评估，不能用最后一行覆盖通知。LuaJIT FFI 明确签名与字节，不把 Lua 字符串认为自带 UTF-8。

Python prismatoid 的 cffi、平台和内置版本按实际包核实，不假定永久只 x64。外部进程架构可独立选择；原文“x86 唯一路线是外部 x64”删除，匹配 Tolk／NVDA 等仍可用。

## 编码与退出

guest 文本可为 UTF-16BE 或自定义字典／glyph 表，先按正确端序解码，再把按钮图标换可读词。未知字符记录，不清空全部非 ASCII。

退出的最后消息用有界完成／玩家确认策略，不固定强制等两秒；即时取消仍可关闭。音频提示用能正确排队／混合的原生设施，避免共享单播放器吞提示。

RetroArch narrator 可覆盖宿主菜单与 OSD；其实际读屏器／TTS 路线按版本测试，不无条件断言不能走玩家读屏器。避免双声，见 [Prism API](../../../.dsh/skills/speech/prism-api.md)。

