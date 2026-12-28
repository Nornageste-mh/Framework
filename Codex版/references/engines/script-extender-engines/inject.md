# 脚本扩展器与社区框架：加载

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 分别使用现成接口

Creation：匹配 CommonLib／Address Library 和 SKSEPluginLoad／F4SE／SFSE 入口，加载期只登记，数据就绪后装钩子。插件与 esp／esl 的目录、load order 各自验证。

OpenMW：上游 Lua 的沙箱与 Hortator 的 openmw.accessibility 区分；不能默认上游任意版本无法说话或所有 Hortator 版本相同。引擎 fork／Lua 包独立记录，不自动替换现有安装。

Witcher 3：原生注解脚本与 ASI 可组合，原版强调 lowercase mods、mods.settings 和 DX11／DX12 两目录；按真实构建验证，不无条件向两个目录部署。脚本到 native 的接口须证明确实允许，不能把替换任意原生函数作为泛用沙箱逃逸方法。

Cyberpunk：RED4ext Query／Supports／Main 与 Redscript 桥，原版 blackboard 按脚本名回调是案例限制；先查实际调度，避免 native 方法登记后永不命中。

RE：REFramework.NET PluginEntryPoint 或 Lua on_lua_state_created 与原生模块，匹配框架及 Desktop Runtime。控制台隐藏与焦点返回只针对自己窗口，不反复抢游戏焦点。

Source／Source 2 的服务器插件在单人 listen 模式为**未测试**，先研究而不承诺。

## 证据与构建保护

扩展器日志＋自己入口日志分别记录 DLL 与代码执行，语音再单独验证。地址数据库缺项可能使进程退出，必须在调用前可感知拒绝未知构建；不能只包 try/catch。

WitcherScript 全量编译失败可能阻止启动，更新前比签名，给可读日志和回滚。Release 构建避免调试 assert 案例，但也应在可控调试环境检查正确性；原文“只可 Release”不是禁止开发调试。备份按当前版本，不发布原脚本。

