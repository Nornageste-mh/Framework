# Prism 0.18.2 C API 参考

来源：Game Access Kit 0.1.0 的版本 API 资料；本次另于 2026-09-30 核对官方 [v0.18.2 头文件](https://raw.githubusercontent.com/ethindp/prism/v0.18.2/include/prism.h)。这是固定版本参考，不承诺当前主分支或其他版本同样适用。发行时以实际压缩包的头文件、DLL 和哈希匹配为准。

## 调用与数据

Windows 的 PRISM_CALL 为 __cdecl，C bool 是单字节。输入和返回字符串是零终止 UTF-8，不使用系统 ANSI 代码页。PrismError 成功为 PRISM_OK（0）；记录原错误码和 prism_error_string，句柄不透明，后端只由一个确定线程调用。

## 生命周期

- prism_init(PrismConfig* cfg) 返回 PrismContext*；传空指针使用默认配置，返回空时初始化失败。
- prism_registry_create_best(ctx) 返回已初始化的合适后端；空表示无可用后端，须记录且不给出成功发声结论。
- prism_backend_name(backend)、prism_version_string() 返回 UTF-8 文本，可记录实际后端与版本。
- prism_backend_free(backend) 后 prism_shutdown(ctx) 释放；在拥有后端的线程安排停止与退出，不能在 DllMain 或进程分离中等待。

源技能的“多数模组让进程回收”是退出案例，不作为所有宿主的固定要求。可热卸载必须明确清理；不可保证安全热卸载则注明不支持，不能释放仍由工作线程使用的 DLL。

## 输出、停止与结果

- prism_backend_output(backend, const char* text, bool interrupt) 输出语音及可用盲文。
- prism_backend_speak(backend, const char* text, bool interrupt) 仅语音。
- prism_backend_stop(backend) 请求停止输出。
- interrupt=true 请求打断，false 请求排队；应用自身的过期队列仍需清理，不能仅靠参数声称整个队列正确。
- 来源指出 NVDA／JAWS 的 output 可在语音后返回盲文部分错误；不能收到错误就立即重复整句，避免双读。目标后端实测确认该行为。

## 编码和诊断

C# 使用 Encoding.UTF8.GetBytes(text + 零字符)，bool 参数按 UnmanagedType.I1；UTF-16 原生文本用正确转换函数。无效 UTF-8 可能返回 PRISM_ERROR_INVALID_UTF8 并无声，应修编码，不能删中文或重音。C++ 源码编译核对 /utf-8。

prism_error_string 返回可读错误。prism_set_log_handler 使用同版本 PrismLogHandler 结构及 callback，必须保留回调寿命；仅将 PRISM_LOG=trace 写到 stderr 可能在游戏里不可见。

NVDA 重启可能令原连接失效；如何重建、何时释放和是否回退由当前版本与宿主实测决定，不能永远吞掉 PRISM_ERROR_INTERNAL。

## 后端与发行范围

来源列出 NVDA、ZDSR、PC-Talker、Boy PC Reader、JAWS、ZoomText、OneCore、SAPI 等 Windows 后端及排序；实际可用性以编译选项、版本和玩家机器为准。示例 NVDA 通道不需额外 nvdaControllerClient DLL，不由此删除其他语音实现的依赖。

来源工具固定 x64 包，其他架构及 x86 自编译不由本参考保证。Tolk 兼容层在原研究中未由游戏完整验证，保持未验证标记。Prism 使用 MPL-2.0，记录通知及对应源码获取方式。
