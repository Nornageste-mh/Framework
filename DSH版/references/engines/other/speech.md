# 其他与混合运行时：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## JVM 与绑定

[prism-java](https://github.com/minecraft-access/prism-java)（原版标 MPL 2）使用 jextract／FFM，原版指向 JDK 22+；按实际 bindings 的最低 JVM 核实。老 JVM 可用 JNA／JNI，UTF-8 字节、cdecl、一字节 bool 和句柄长度明确验证。

Tolk JNI 与 Prism 的 Tolk C shim 导出不同，**不能简单替换已有 JNI DLL**。Tolk 保留；不把“Prism 有兼容 shim”写成全场景兼容。

HashLink hdll 的 native speech 为原版**无障碍未测试**；沙箱脚本可使用允许的日志／stdout bridge，不默认用 hook 绕沙箱。native 引擎／Source SDK 链接要按各自许可核对，Prism 的许可摘要不替代权利处理。

## 外部进程与生命周期

Python wrapper 是候选而非必需，架构可独立于游戏；不要求永久 x64。使用与读屏器同会话／桌面，诊断失联和无后端。log tail 有顺序、截断／锁与当前会话处理。

JVM unload 崩溃是原版案例，采用明确生命周期、回调注销和有界释放，不普遍跳过所有清理。原生 TTS 是否走读屏器和点显按具体引擎验证；已有有效 native 无障碍先保留，避免双读。见 [Prism API](../../../.dsh/skills/speech/prism-api.md)。

