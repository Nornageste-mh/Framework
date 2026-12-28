# 其他与混合运行时：界面文本

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。JVM、Haxe、Flash、旧虚幻、Valve 和混合运行时分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 现有无障碍先评估

narrator／TTS／subtitle 不自动意味着完整菜单；先测真实覆盖，再补缺项，不默认接管全部输出。Minecraft narrator、ScummVM text manager 的覆盖按版本和游戏分别确认，原文“约三十目录”只作来源统计。

JVM 每屏补丁和 review buffer 可研究，历史滚动内容与当前可见内容要明确区分。Coherent／CEF 等先检查当前是否有可用辅助技术树，不绝对宣称嵌入浏览器都无窗口／无键盘。缺失时用合法 DOM 来源、明确虚拟焦点与实际激活路径。

Scaleform 两级 object／text 读取按游戏绑定核实。UE1／2 方法为**无障碍未测试**。混合产品的 native UI 与 guest RAM 各有独立可见性／数据完成证据；一个屏幕证明不能覆盖另一部分。

## 后备与范围

ID 到本地化表可本地生成，只输出当前玩家可知内容，不上传原游戏文本档。log／stdout 仅承载模组明确发的内容；game API 未提供菜单就不能声称覆盖。OCR 风格字体质量为**未测试**，无完整信息时记录缺口。

devtools 只用于受控本地开发，交付不留下开放端点。关闭页面旧文案不得复用，名称与状态读取规则见 [界面阶段](../../../.dsh/skills/screen-text/SKILL.md)。

