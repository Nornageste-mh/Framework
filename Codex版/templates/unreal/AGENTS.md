# 虚幻项目：助手入口

复制本文件到新项目根目录作为 AGENTS.md，同时保留模板 docs、当前技能和参考。通用规则只维护一份。

1. 必须读 `docs/project-rules.zh-CN.md` 和 `docs/engines/unreal-rules.zh-CN.md`。
2. 项目总入口只保留指引、模块索引、近期修改和下一步；各模块独立文档，详见docs/project-documentation.zh-CN.md。已有项目沿原入口位置，不复制第二份总表。
3. 读 `docs/game-api.md`、当前指纹与输入记录，按 `docs/workflow.zh-CN.md` 和当前技能推进。
4. 只在已确认的游戏线程操作 UObject，不用 Lua 构造通知建立转场链；pcall 和旧对象 IsValid 不是原生崩溃保险。
5. 读取／反馈沿真实生命周期，无事件请求不扫描，轮询需另有证据与范围授权；语音按本项目策略统一处理，模块清理不全局停读。浏览与动作分离，Prism、Tolk和外部服务按证据选择。
6. 使用自己的 Lua／原生构建、部署与恢复流程，不套 Unity 样板；分别记账静态、探针、正式和稳定验证。

图片／动画、按键图标和人物上下文任务，分别读 .agents/skills/game-audio-description、game-control-hints、game-context-glossary 的SKILL.md；不把Unity的图集、控件或生命周期接口套用为虚幻事实。多人交接沿docs/local-profiles.zh-CN.md，不携带活动身份。

游戏、UE／UE4SS 构建、Shipping 程序、架构、读屏器和语音：待确认。

维护模板时读 docs/integration 的方案与执行记录，不要求先建立或运行游戏。
