# 可选 Windows 直接语音样板

本目录提供直接调用争渡、SAPI5 或 NVDA 控制器的可选起点，不替换模板既有的 Tolk、Prism 和原生无障碍路线。先读 [Windows 原生语音后端与直接调用](../../../docs/speech/windows-native.zh-CN.md)，确认现有方案为什么不足，再只选**一条**已经证实适合当前游戏与玩家的路线。来源与许可记录在 [A11yFramework 许可记录](../../../docs/integration/old-framework-license.txt)。

## 文件

- `Zdsr.cs.template`：ZDSRAPI 动态加载、注册表与安装目录候选、版本不匹配时有限换候选、`GetSpeakState` 判可用性和可选点显导出。
- `Sapi.cs.template`：通过 `CoCreateInstance` 与 `ISpVoice` vtable 调用 SAPI5，异步输出，打断时清理队列。
- `Nvda.cs.template`：直接调用 NVDA 控制器客户端的探测、朗读和停止。
- `ScreenReader.cs.template`：接到共享 `SpeechQueue` 的包装示例，当前示例使用 `Zdsr`；也可以按所选路线替换为 `Sapi` 或 `Nvda`。

把共享 `SpeechQueue`、所选后端适配器和需要的包装复制到项目后，统一 `NAMESPACE` 占位并只保留一个同名 `ScreenReader`。包装中的 `Initialize`、输出、停止和清理回调都在语音所有者线程执行；不要在加载器锁中初始化原生库，不要把游戏对象传入该线程。

## 选用条件与边界

- 所有成员都按单所有者线程使用。适配器自身不加锁来掩盖跨线程调用；若实现需要额外队列或恢复定时器，先按模板规则记录证据、授权和停止条件。
- 初始探测只在已核实的生命周期或玩家触发点调用。失败后不循环重试；ZDSR 在每次真实输出前检查 `GetSpeakState`，因此 DLL 已加载且 `InitTTS` 成功时，读屏器稍后恢复可在后续输出请求中被观察到。DLL 缺失或初始化失败后若要再次探测，需由项目明确触发 `Shutdown` 后再 `Initialize`，不能默认每句重扫。
- `Zdsr` 的可用性是最近一次 `GetSpeakState` 结果，不证明玩家听到了声音。`Speak` 返回 0 不是可用性判据；读屏未授权或退出时也返回 0。官方返回码含义集中在 `DescribeState` 和 `DescribeSpeak`。
- ZDSRAPI DLL 不在本模板内。默认先找注册表登记位置和安装目录，再考虑插件目录与宿主目录。若设置环境变量 `A11Y_ZDSR_DIR`，样板只尝试该变量列出的目录（多个目录用分号分隔），不再回退默认候选，便于诊断和固定测试环境。分发 DLL 前自行核对争渡许可与官方建议。
- SAPI 是系统语音，不是读屏器语音；它不提供读屏队列语义或点显。`Initialize` 用 `CoInitializeEx`／`CoCreateInstance` 创建 `ISpVoice`，`Speak` 带 `SPF_ASYNC`，打断时加 `SPF_PURGEBEFORESPEAK`，`Shutdown` 在同一个所有者线程释放并调用 `CoUninitialize`。vtable 槽位来自 SAPI 头文件；不同系统组件仍需在目标机器核对，不能在非 Windows 平台调用。
- NVDA 适配器需要匹配架构和加载路径的 `nvdaControllerClient.dll`。Tolk 已带客户端时不要重复部署同名不同版本。`Initialize` 只探查一次运行状态；NVDA 后启动时需由项目明确再次调用。`Shutdown` 只清适配器状态，`DllImport` 不会卸载原生库。某项失败后不做隐式重试，输出前核对错误日志。

## 替换后端

`ScreenReader.cs.template` 用 `Zdsr` 展示完整接线。若项目确认使用另一条路线，把下列对应调用换成所选适配器，保留同一个 `SpeechQueue` 和同样的完成规则：

- SAPI：`Sapi.Initialize()`、`Sapi.Speak(text, interrupt)`、`Sapi.Stop()`、`Sapi.Shutdown()`；可用性看 `Sapi.IsAvailable`，初始化和释放仍由所有者线程完成。
- NVDA：`Nvda.Initialize()`、`Nvda.Speak(text, interrupt)`、`Nvda.Stop()`、`Nvda.Shutdown()`；需要 NVDA 后启动恢复时由项目确认触发再初始化。
- 32 位与 64 位程序不要混用 DLL 文件名；SAPI 走系统 COM，但仍要核对目标运行时和当前位数。

## 最低验收

1. 用目标项目框架离线编译所选适配器与包装，不调用真实 DLL 时只能算静态／编译证据。
2. 在临时授权环境测试 DLL 缺失、错误位数、版本不匹配、读屏未运行／未授权、初始化失败、停止和退出清理；观察日志是否只记录真实失败且没有刷屏。
3. 在目标游戏和读屏器实际测试中文与目标语言文本、自动排队、主动打断、显式停止、读屏器开关或重启、退出重进；SAPI 还要确认系统音色、语速和音量与玩家期望一致。
4. 把结果、未测组合和失败原因写进项目模块文档。模板离线检查和适配器编译通过不代表任何游戏、读屏器或音频任务已经验证。
