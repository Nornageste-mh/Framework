# 代码与项目样板使用说明

所有占位值都需要按当前证据替换。Mono 可选 BepInEx／MelonLoader；BepInEx IL2CPP 使用自己的 Load 入口。其他引擎先读对应参考，不能直接把 C# 样板当作可运行项目。

项目文件以 GAME_DIRECTORY、GAME_DATA_DIRECTORY、RUNTIME_DIRECTORY、TARGET_FRAMEWORK 等标识明确路径和运行时；Assembly-CSharp 也可能不是实际逻辑程序集，按当前游戏删除／补充所需引用。反编译、模板、助手入口和 scripts/checks 宿主替身排除出模组编译，构建不复制进游戏。NAMESPACE、MODNAME、AUTHOR、COMPANY、GAME_NAME 按项目填写；诊断中的占位文字也需替换。

共同 Loc 默认中文模组提示，但游戏语言来源保持未知，必须接入真实设置后才能称为支持游戏语言切换；可按需求增加语言。Handler 构造函数接收当前选择读取函数，返回 PageId、ItemId 和当前 Text：同名不同项可分别朗读，值变化与主动重读都重新读数据，焦点本身不执行动作。

Tolk 样板与 [Prism 样板](speech/prism/README.zh-CN.md) 都需 shared/SpeechQueue。它依赖 BlockingCollection、线程与相应集合 API，必须核对目标运行时；不能靠 LangVersion 让旧运行时拥有缺少的 API。应用队列有 128 项上限，中断／停止清除待播消息；初始化与清理在同一线程。native 返回值和失败有日志。实际后端排队、点显、读屏器迟到／重启和退出须游戏内验证，不能把 FIFO 提交顺序当成语音完成保证。

Windows 上需要直接调用争渡、SAPI5 或 NVDA 时，可评估 [Windows 直接语音样板](speech/windows/README.zh-CN.md) 与[选型说明](../docs/speech/windows-native.zh-CN.md)。这些是可选单路线适配器，不默认建立多后端自动回退或定时重试链；ZDSRAPI 等第三方 DLL 不由模板附带。玩家重听内容可选用 [ReplayBuffer 样板](shared/ReplayBuffer.cs.template)，并与[重读缓冲区说明](../docs/speech/replay-buffer.zh-CN.md)及当前单一语音出口核对；它同样不是强制结构。

shared/ReflectionHelper 的普通异常处理只处理托管错误，不能保证原生内存安全；默认值不能作为真实状态。只使用已证明字段，不运行命名猜测作为正式依据。

新项目使用 shared/project_status.md.template 建立唯一根记录；game-api 样板按引擎选择。构建／部署／恢复样板在 project-scripts，复制后填清单再运行；不自动执行安装。

IL2CPP 取证使用 [shared/il2cpp-evidence.md.template](shared/il2cpp-evidence.md.template)，按问题复制到 docs/reverse-engineering，在唯一状态中链接。它记录版本、工具、恢复质量、地址别名、ABI、生命周期与运行边界，不预填案例 RVA、键位或字段；方法见 [专题指南](../docs/il2cpp-reverse-engineering-guide.zh-CN.md)。

自定义原生工程使用 [shared/native-evidence.md.template](shared/native-evidence.md.template)，记录程序／资源指纹、工具、代理导出、成品 ABI、补丁恢复、完整输入、动作结果、IPC、日志和验证。方法见[工具／加载指南](../docs/native-engine-modding-guide.zh-CN.md)与[UI／输入指南](../docs/native-ui-input-guide.zh-CN.md)。这是证据起点，不预置游戏地址、认证或通用机器码跳板；复制后修正引用，不另建项目总状态。

## 策略与证据边界

语音样板的Say／SayQueued及应用队列是可选的起点，不是强制套给已有语音后端的打断规则。采用前按项目所选策略核对；正常页面关闭不能因清理调用全局Stop截断别处语音。专题记录样板随 `.dsh/skills/` 中的图片口述、原生操作提示和上下文术语库技能提供，按任务用 DSH `skill` 工具加载并复制所需样板，不生成无用空档案。

## 项目与模块记录样板

shared/project_status.md.template是精简总入口，shared/module.md.template供每个实际模块单独建立正文；shared/game-api.md.template及unreal对应文件只维护共享契约与模块接口索引。来源、问题、失败路线和逐项验证放模块文档，总入口只同步近期摘要和下一步。详见[文档分工](../docs/project-documentation.zh-CN.md)。

## 调查、交互形态与验收样板

- [shared/feasibility.md.template](shared/feasibility.md.template)：调查阶段产物，记录公开资料、测试便捷通道、真实文本来源、最贵三处、范围、复现与未验证项；配合[调查技能](../.dsh/skills/game-recon/SKILL.md)使用。
- [shared/interaction-form-check.md.template](shared/interaction-form-check.md.template)：界面实现前必须完成的 A／B／C 判定、逐界面键盘能力与原生入口、反模式自查、玩家验收和遗留缺陷；依据见[交互形态指南](../docs/interaction-form-guide.zh-CN.md)。
- [shared/test-questionnaire.md.template](shared/test-questionnaire.md.template)：玩家验收问卷，覆盖安装恢复、交互形态、文本语音、选项重读、其他功能、关闭模组回归、稳定性和反馈附件；未测项不得写成通过。
- [player-docs/README.zh-CN.md](player-docs/README.zh-CN.md) 及[安装说明样板](player-docs/install-guide.zh-CN.md.template)、[常见问题样板](player-docs/faq.zh-CN.md.template)、[第三方组件与声明样板](player-docs/third-party-notices.md.template)：发行包面向玩家的说明骨架，只填写当前已验证版本、读屏器、语言、按键和限制，日志含游戏原文时提醒私下发送，并按实际依赖列出第三方许可与来源。

这些样板与[发布指南](../docs/distribution-guide.md)、[部署清单](../docs/deployment-manifest.zh-CN.md)及[主规范](../docs/project-rules.zh-CN.md)一起使用；不预填具体游戏、后端或未经验证的快捷键。
