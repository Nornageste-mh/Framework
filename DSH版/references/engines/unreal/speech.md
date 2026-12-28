# 虚幻引擎：语音

来源：Game Access Kit 0.1.0 的 Unreal 六专题，经授权中文整理。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 和 [UE4SS 专有安全规则](../../../docs/engines/unreal-rules.zh-CN.md) 为准。案例和历史版本范围不等同于当前验证。

## 绑定与线程

Tolk 主路线保留；Prism 是可选后端。Lua C 模块以完整路径加载库、GetProcAddress 解析固定版本必需导出，向 Lua 暴露最少的 say／stop 接口。只有确实可缺省的功能才标为可选；缺少必需 API 不继续运行。C++ 模组直接按同一头文件绑定。

luaopen 或 on_unreal_init 用于建立受控语音所有者，不必在回调内直接执行全部初始化。禁止 DllMain 初始化。游戏／Lua 线程只传已完成字符串；专用语音线程完成 init、输出、停止、释放。键盘回调和异步任务不能凭名称假定在游戏线程。

## 文本编码

Lua 字符串是字节序列，**不是天然 UTF-8**；UE4SS FText:ToString 的实际输出编码须核对所选版本和中文样本。确认 UTF-8 后可直接传输。C++ 的 TCHAR／FString 转换依据平台宽度和引擎宏，Windows UTF-16 方案可使用 WideCharToMultiByte(CP_UTF8)，长度、错误与零结尾均检查。

不要使用不同模组的同名 Prism 模块作为未经核验的依赖。API、点显错误、队列中断及所有权详见 [Prism API](../../../.dsh/skills/speech/prism-api.md)。日志只能证明对应层已加载，实际朗读仍需玩家与读屏器验证。

