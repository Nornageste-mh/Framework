# RPG Maker、网页与视觉小说：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。不同子引擎分别验证，不把整个分类当作同一运行时。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 选择输出路线

真实 DOM 优先正确语义与浏览器辅助技术。需要状态通知时，polite／assertive live region 必须可被辅助技术感知，不能 display:none／hidden。显式应用队列、重复内容时机和打断按实际读屏器测量，不能保证 ARIA 提供强制停止或“点显免费完成”。

Node 到 Prism 的外部辅助进程在原版为**未测试**，需要消息边界、关闭、架构和文本编码；不为已有 DOM 默认增加此依赖。

RGSS／mkxp-z 的 Win32API 整数接口可能截断指针，桥接库自己保管句柄，只暴露扁平数据。cdecl 与 Ruby 包装实际约定须核实，缺库有可感知诊断与回退。x86 不默认自行编译不受支持的 Prism，可选择匹配 Tolk／NVDA。

Ren'Py config.tts_function 是可研究接口；原版 Prism 端到端为**未测试**，旧客户端案例只证明部分连接。ctypes 明确 argtypes／restype／cdecl／UTF-8／完整路径，保存原函数并提供恢复，避免递归回退。配音期间自朗读可能不播，需要直接捕获当前行。

外部 Textractor／剪贴板适配主要覆盖文本，不自动覆盖菜单与打断。

## 中文与重复

旧 RGSS／Ruby 字符串不一定天然 UTF-8；通过当前游戏的实际编码和转义转换器核实。游戏转义、变量、人物名完成后再输出。重复 live region 可异步分离清除与写入，但几毫秒不是通用保证；用实测及有界队列避免漏读、旧消息和双声。

