# GameMaker：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理；案例中的运行时与工具版本只作历史依据。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## GML 与桥接

经典 external_define／external_call 的常用签名只提供 double 和字符串，参数个数限制随运行时核对。Prism 的指针与结构不能直接按数值硬塞；桥接可导出 cdecl 的 sr_init()、sr_speak(utf8, interrupt)、sr_stop()，返回明确状态的 double。Tolk／NVDA 也可使用对应桥接，不强制 Prism。

初始化、创建、输出、停止和释放交给同一所有者；GML 入口只传完成文本。不在 DllMain 初始化。原文“GML 单线程所以同步调用总是合适”改为实际耗时和后端线程要求验证，不能阻塞游戏或跨线程混用。

## 位数、编码与布局

原版 Prism 发布面向 x64，且提到维护者不支持 x86；其两个案例的定制 x86 不成为模板官方支持。x86 先评估成熟匹配后端；若自行编译 Prism，明确实验状态、源版本、ABI、测试与回退。

external_define 的库路径和数值常量按运行时／编译器验证。Studio 1.4 案例证明某布局，Studio 2+ 的相同放置在原版为**未验证**。缺库不得沉默视为成功，写中文故障与日志。

原资料称 GML 提供 UTF-8，当前目标仍需中文样本和实际字节验证；无效 UTF-8 不重复猜编码。返回字符串保有稳定生命周期。AVX-512 三字节损坏报告为**未证实**。YYToolkit 原生插件可直接绑后端，但仍遵守线程与位数。

API 和中断见 [Prism 参考](../../../.dsh/skills/speech/prism-api.md)。

