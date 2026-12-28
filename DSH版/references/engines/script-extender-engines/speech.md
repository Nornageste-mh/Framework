# 脚本扩展器与社区框架：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 各绑定的差异

Creation 可静态链接或在自己目录动态绑定 Tolk／Prism；数据加载消息与窗口存在都不是所有后端必需条件，选择明确安全入口。UTF-8／UTF-16 来源分别验证。

OpenMW fork 的 facade 可从主线程调扩展对象；原版 Lua worker 静音案例不能证明所有原生后端必须同样调度。单一语音所有者与引擎线程分别设计。

WitcherScript 字符串的 UTF-16、长度和尾部零字符核实后转换。RED4ext 静态 Prism 的 BUILD_SHARED_LIBS、运行时库、后端依赖与 COM 头按精确构建；不无条件强制 /MT 或全局禁止 WIN32_LEAN_AND_MEAN，使用正确局部 include 配置。

RE 的 prismatoid 0.4.0／Prism 0.17.3 是原版组合，不与本模板 0.18.2 头文件混用；可自行明确 P/Invoke。Cyberpunk 字符串也不能只凭原文“天然 UTF-8”跳过中文检查。

Source 的 native 服务器输出不能保证在玩家客户端被听见；VScript 文件桥仅为**未测试提议**。

## 统一规则

Tolk 保留、Prism 可选。一个所有者处理后端和队列，跨线程仅文本；静态链接、native DLL 与 wrapper 各自保留许可。x86 能力不因原案例均 x64 就忽略。见 [Prism API](../../../.dsh/skills/speech/prism-api.md)。

