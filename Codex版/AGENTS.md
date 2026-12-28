# 游戏无障碍模组：助手入口

本入口使用中文模板的约束，适用于 Codex（GPT）及能读取本文件的助手。游戏、引擎、运行时、加载器和语音由当前证据决定，不默认 Unity 或 Prism。

## 技能与路径

- 七个阶段技能在 `skills/<name>/SKILL.md`，总路由与四个专题技能在 `.agents/skills/`。按当前目标只读取对应阶段或专题，不一次装入全部阶段、全部参考或历史记录；若当前 Codex 环境已提供技能目录，先加载对应技能，再按路径读取所需文件和参考。
- 路径解析：Markdown 链接按所在文件位置解析；正文或技能中的 `docs/...`、`references/...`、`templates/...`、`scripts/...` 按项目根目录解析；技能内 `references/...` 相对链接按该技能目录解析。

## 开始工作

1. 必须先读 [docs/project-rules.zh-CN.md](docs/project-rules.zh-CN.md)，它是通用约束的唯一主文档。完整复制模板后保留本入口与主文档的相对位置；项目特例在入口或主文档明确记录，不复制第二份逐渐分叉的规则。
2. 新项目读 `docs/setup-guide.md` 与 `docs/workflow.zh-CN.md`；继续项目先读已声明的唯一总入口（默认 `project_status.md`），再按索引只读本轮相关模块文档。总入口只保留指引、近期修改、模块摘要与下一步；详细来源／实现／问题／验证分模块处理，见[文档分工](docs/project-documentation.zh-CN.md)。可行性阶段使用 `templates/shared/feasibility.md.template`，界面实现前按 `templates/shared/interaction-form-check.md.template` 与[交互形态指南](docs/interaction-form-guide.zh-CN.md)完成判定；玩家验收使用 `templates/shared/test-questionnaire.md.template`。
3. Unity 读 `docs/engines/unity-rules.zh-CN.md`；虚幻读 `docs/engines/unreal-rules.zh-CN.md`；自定义原生引擎读 `docs/engines/native-rules.zh-CN.md`。各引擎按已确认家族查 `references/engines/<family>/` 当前专题，不将原生规则自动套给全部家族。
4. 读取本功能的 `docs/game-api.md`、输入、指纹与未知记录，再按上述技能与路径读取 `skills/<name>/SKILL.md` 中当前中文阶段技能。
5. 结束前先更新对应模块主文档与证据，再同步总入口的一两句近期摘要和链接；不把完整排障和日志追加到主文件。维护模板自身时先读 `docs/integration/analysis-and-plan.zh-CN.md` 和 `execution-status.zh-CN.md`，不套用游戏运行门槛。

## 不得遗漏的约束

- 用户现有要求／授权优先；主规范约束技能和历史参考。语音按本项目已确认策略统一处理，模块清理不全局停读，普通输出不叠加停止。
- 原文取当前版本／对象／语言，不用内部名或猜写替代。图片／身份／按键提示分别核对来源与上下文，浏览零业务动作；玩家反馈、代码机制与本次原因分清。
- 接入真实原生生命周期并在本轮状态提交后读取；无事件请求不扫描，固定等待／循环重试不当事件。轮询或时钟属需证据与范围授权的例外，300ms不是许可。
- Tolk、Prism、原生无障碍和外部服务按证据选择，Prism 为可选实现。
- 构建与部署分开，静态、构建、探针、玩家实机与稳定性分别记账。
- 中文短段落和列表沟通，不用管道表格；代码注释与开发日志可英文，正式提示本地化。

## 适用专题自动接入

按任务读取对应技能，不必让用户重复点名：

- 图片字、CG、动画、指认图的缺失信息：[图片口述](.agents/skills/game-audio-description/SKILL.md)。
- 原生键帽、手柄图标、动态操作栏：[操作提示](.agents/skills/game-control-hints/SKILL.md)。
- 人物／物品／地点与图像及剧情的对应：[上下文术语库](.agents/skills/game-context-glossary/SKILL.md)。

可选能力：用户提出独立帮助、无障碍设置、音效试听或首次引导等具体需求后，读取[可见无障碍面板技能](.agents/skills/game-accessible-panels/SKILL.md)。它先调查目标游戏的UI／输入／绘制，再实现所需界面，不要求所有项目制作整套面板。

需要多人交接时读[本地档案规则](docs/local-profiles.zh-CN.md)，先明确身份再操作其机器环境；本会话已说明则不重复问。模板维护记录与具体游戏状态分开，不复制其他游戏姓名／绝对路径／特殊玩法授权。

## 项目填写

- 游戏与构建：待确认。
- 引擎家族与精确版本：待确认。
- 真实程序、架构、安装目录：待确认。
- 唯一状态文件：`project_status.md`；已有项目填写真实路径。
- 加载器、语音、读屏器及用户经验：待确认。
