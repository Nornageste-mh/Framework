# 新游戏无障碍模组项目起步指南

本指南供第一次使用模板时阅读。DSH 自动加载根目录 [AGENTS.md](../AGENTS.md)（同级 `CLAUDE.md` 保持同文以便去重并兼容 Claude），所有引擎共用[中文主约束](project-rules.zh-CN.md)。确认引擎后再读专有规则；虚幻项目可使用 `templates/unreal/AGENTS.md` 适配入口。按任务用 DSH 的 `skill` 工具加载 `.dsh/skills/` 中的阶段或专题技能，不要只凭目录摘要推断正文。不要把占位符、其他游戏的键位或工具版本当作目标游戏事实。

## 一、和用户确认目标

用读屏器容易浏览的短问题逐项确认，已经得到的答案无需重复询问：

1. 你对编程和模组开发有多少经验？回答决定后续解释的详细程度，不影响开发者能否提出技术要求。
2. 游戏名称、发行渠道与安装目录是什么？用户若不知道目录，先用只读方式帮助查找。
3. 你对游戏本身有多熟悉？若尚不熟悉，优先通过原版教程、界面文字与玩家实际操作建立任务流程，不凭模组猜剧情或机制。
4. 希望先解决哪个具体操作？例如进入主菜单、阅读对话或浏览背包。优先选能用最小证据和可恢复操作验证的页面。
5. 目标读屏器、游戏语言和用户希望支持的语言是什么？模组自有提示始终走本地化资源。

若用户是在继续已有项目，先读 `project_status.md` 的活动候选、已收玩家反馈、待验证项和下一步；不能只因问候就假设项目状态或自动部署。工作结束前更新状态。

工程在多人之间传递时，先按[本地档案](local-profiles.zh-CN.md)确认本次使用者并分离路径、偏好和备份；本会话已明确则不重复问。当前活动身份不写进可传递文件，公共工程不硬编码机器路径。

## 二、确认游戏与引擎

先核对**真实可执行文件**、游戏版本、精确引擎版本、位数、运行时和关键文件哈希。目录名、`.pak`、某个 DLL 或曾经成功的旧日志都只能提供线索。只读调查详情写入环境／加载模块文档与docs/reverse-engineering/build-fingerprint.md，总入口只保留摘要和链接。

### 如果有官方源码或模组 SDK

优先核对它能否访问当前功能所需的 UI、文本、状态和原生动作。若适合直接修改游戏源码或使用官方插件接口，就从对应代码建立证据；不额外引入加载器与反编译流程。公开源代码的授权与发行范围仍须遵守其许可。

### 如果是 Unity

区分 Mono 与 IL2CPP，检查 Unity 版本和位数，再选择与当前游戏匹配的 MelonLoader、BepInEx 或官方方案。先保存可恢复的原版启动基线，再测试“仅加载器”，最后测试“最小模组”；失败时按层归因，不连续叠加多个候选。

Mono 可用目标游戏程序集或源码查真实方法体；IL2CPP 的 DummyDll 通常只给签名，必要时看原生代码或定向探针。只收集当前功能需要的类型、签名、状态入口与文本资源；私有逆向资料放在 `reverse/` 或 `decompiled/`，绝不进入 Git 或发行包。旧版 Unity 的额外调查见 `legacy-unity-modding.md`。

IL2CPP 的工具分工、恢复质量、Ghidra 复用、地址／ABI 核对和 CDB 排错见 [专题指南](il2cpp-reverse-engineering-guide.zh-CN.md)。用 [证据记录样板](../templates/shared/il2cpp-evidence.md.template)保存本轮输入、工具参数、成功／失败与运行边界，并在唯一项目状态中链接；不默认全量导出或复制案例地址。

Unity Mono 起点使用所选加载器的 `templates/melonloader/` 或 `templates/bepinex/`；BepInEx IL2CPP 使用独立的 `templates/bepinex-il2cpp/`，不能套用 Mono 的 Awake 入口。再加入 `templates/shared/` 中确实需要的样板。`NAMESPACE`、`MODNAME`、游戏匹配条件和程序集路径必须根据目标项目填写；不要照搬作者机器的绝对路径。

### 如果是虚幻引擎

从 Shipping 程序、UE 版本与位数建立原版启动基线。优先检查官方 SDK，再评估 UE4SS 的当前游戏兼容性；分层验证原版、仅加载器和最小模组。阅读[中文虚幻引擎无障碍开发指南](unreal-accessibility-guide.zh-CN.md)，将[虚幻项目 DSH 入口](../templates/unreal/AGENTS.md)复制为新项目根目录的 `AGENTS.md`，并按需保持同级 `CLAUDE.md` 同文。UE4SS 的 Lua／原生线程与对象生命周期规则不能套用 Unity C#／Harmony 样板。

### 如果是自定义原生引擎

先读[原生规则](engines/native-rules.zh-CN.md)，按[工具与加载流程](native-engine-modding-guide.zh-CN.md)核对 PE、原件转发、构建／资源指纹、ABI 和私有数据库。Ghidra、x32dbg／x64dbg、ILSpy、FFDec 或已有游戏工具各自回答一个问题，不要求全部安装，也不默认重做全量逆向。

旧控件、GDI 或 GFx 页面按[UI 与输入指南](native-ui-input-guide.zh-CN.md)证明生效资源、当前 owner、完整按键、真实焦点和动作结果；用[原生证据样板](../templates/shared/native-evidence.md.template)绑定本轮来源与未知。Tolk／Prism、文件 Helper／常驻管道分别选择，编译成功不证明代理、语音和页面可用。

### 如果是其他引擎

先记录官方扩展方式、文本与输入 API、目标平台和语音桥。Unity 与虚幻样板仅供比较，不作为该引擎的可运行起点；把未知项明确记录下来。

## 三、建立项目记录

所有新项目从templates/shared/project_status.md.template建立精简的根project_status.md总入口；已有项目保留已声明路径。总入口只放指引、模块索引、近期修改及下一步。各实际模块按[文档分工](project-documentation.zh-CN.md)使用[模块样板](../templates/shared/module.md.template)独立记录来源、实现、问题、失败路线、历史和验证；先更新模块正文，再同步主文件短摘要。`docs/game-api.md` 按引擎选择 shared 或 unreal 的样板，不同时维护 NOTEBOOK。按需建立：

- `docs/reverse-engineering/build-fingerprint.md`：游戏、加载器与关键资源版本指纹。
- `docs/reverse-engineering/native-input.md`：原版键位、当前模态 owner、目标读屏器快捷键和模组候选键的实测结果。
- `docs/reverse-engineering/unknowns.md`：搜索为空、证据冲突、签名或线程不明时的待证问题与下一项最小验证。

只把必要的签名、参数、地址、生命周期、行为摘要与日志会话号写入文档；不要粘贴完整反编译方法、字符串库、SDK 转储或游戏资源。

调查阶段从[可行性验证样板](../templates/shared/feasibility.md.template)记录公开资料、测试便捷通道、真实文本来源、最贵三处和范围；按[交互形态指南](interaction-form-guide.zh-CN.md)与[交互形态判定样板](../templates/shared/interaction-form-check.md.template)确定 A／B／C 路线和逐界面证据，未完成判定不进入界面实现。测试便捷通道先查游戏自带调试或开发者入口；确需测试跳转时只在测试构建或默认关闭的调试开关中存在，不注册玩家热键、不绕过限时选择和信息边界、不作为无障碍功能。小型项目可将这些内容并入对应模块文档，但保留结论、证据和未验证项。

## 四、最小加载与语音通路

在开发页面功能前，完成三件可分别验证的事：

1. 模组或插件加载后留下明确的当前候选日志。
2. 目标读屏器实际说出一条模组自有的本地化测试提示。
3. 玩家显式按下**已核实无冲突**的键后，读出一个可核对的当前游戏状态。

加载日志、语音库初始化、实际读屏器输出和当前游戏状态读取是四种不同证据。只看到进程存活或 Hook 注册，不可写成玩家已能使用功能。

若使用 Tolk，先核对游戏位数、目标读屏器和发行包文件。工作区提供的九文件优化版 Tolk 3.0.0 若被选用，发布白名单必须含对应架构的全部九项；细则见[中文主约束](project-rules.zh-CN.md)和 `distribution-guide.md`。Prism 保留为[可选的不同实现](speech/prism.zh-CN.md)，按实际依赖、ABI 和失败恢复能力选择。

## 五、为第一个页面取证

选一个玩家能安全、可重复进入的页面，先写下：

- 页面 owner、打开与关闭、弹窗遮挡和输入归属。
- 当前焦点与真实确认目标、浏览顺序、禁用状态、边界和返回落点。
- 游戏已有名称、说明、值与状态的原文入口，及语言切换行为。
- 原版导航、Submit／Click／购买等动作链，确认后如何重读游戏真值。
- 控件重建、场景切换与读档后的引用失效条件。
- 本轮唯一仍需探针验证的问题，以及玩家可观察的预期结果。

文本获取见 `localization-guide.md`；Unity 私有成员读取见 `unity-reflection-guide.md`；菜单行为见 `menu-accessibility-patterns.md` 与 `menu-accessibility-checklist.md`。输入候选键必须先查 `native-input.md`，不能因为代码搜索未找到某个键就认定安全。

静态资料不足以证明当前对象或实际调用链时，制作最小、默认关闭的探针。一轮只回答一个问题，并记录会话号、前值、动作、后值和恢复状态。搜索为空或证据冲突时停下该项实现，把未知写清楚；其他独立模块可以继续。

## 六、模块与构建

一个界面或独立功能一个模块。入口只负责生命周期、服务初始化和事件分发；优先原生事件、UI 回调、状态通知或已核实 Hook，不默认让每个 Handler 逐帧扫描。浏览只朗读，真实业务动作必须由玩家显式确认并经过游戏原生路径。

只有多个模块确实需要时才提取公共语音、日志、本地化或输入路由。一个模块失败应记录并退出该模块，不阻断原游戏或其他模块；页面关闭、列表重建和切场景后清理旧订阅与引用。

在新项目建立 PowerShell 7 的 `scripts/Build-Mod.ps1`、`scripts/Deploy-Mod.ps1` 与恢复入口。脚本解析并验证绝对目标路径、游戏指纹和覆盖冲突；先构建，再核对输出，再可恢复部署。游戏目录是测试目标，不是源码工作区。

从 [project-scripts 样板](../templates/project-scripts/README.zh-CN.md)建立这些脚本并填写逐文件清单。模板的 `scripts/Test-ModSetup.ps1` 按显式声明的加载器检查文件，可选检查语音库 PE 架构及项目 XML；它不能验证版本兼容、语音实际输出或玩家任务，也不能替代项目专用部署与恢复。参数见[工具说明](../scripts/README.zh-CN.md)。

## 专题任务不再重复约定

图片字／CG／动画、原生按键图标、人物物品与上下文关系出现时，分别使用[图片口述](../.dsh/skills/game-audio-description/SKILL.md)、[操作提示](../.dsh/skills/game-control-hints/SKILL.md)、[证据术语库](../.dsh/skills/game-context-glossary/SKILL.md)。来源与命名边界持续落盘，详细记录只在需要时建立。真实原文、生命周期、排障证据和验收范围默认沿主规范，不待用户重新强调。

## 七、验证和交接

一次改动检查该模块、公共输入／语音边界与一条关键回归路径。记录：静态／构建、已部署、定向探针、玩家正式实机、稳定性，各等级分别成立。没有用户实际运行反馈时只能报告静态、构建和日志明确观察到的边界。

如果探针自动启动游戏，立刻告诉用户本轮要做的按键或操作、预期朗读、停止条件和日志位置，不能静默启动后等待。探针不得未经说明自动购买、覆盖存档或执行破坏性操作。

玩家正式验证至少覆盖进入、浏览、禁用项零动作、显式确认与取消、返回后的焦点恢复和重新进入。快速连按、弹窗、切场景、读档和冷启动按功能风险选择；用[测试问卷样板](../templates/shared/test-questionnaire.md.template)记录环境、交互形态、功能、关闭模组回归、稳定性和反馈附件，未测项写“尚未实机复测”。每轮结束把活动候选、证据、未知、失败路线和验收写入对应模块正文；project_status.md仅同步近期摘要、当前阻碍和下一步链接。

发布前按[发布指南](distribution-guide.md)和[玩家说明样板](../templates/player-docs/README.zh-CN.md)填写安装说明与常见问题，只列当前版本验证过的版本、读屏器、语言和按键，不写“已部署即已验证”；涉及人机分工和证据存档时参考[人机协作与证据纪律](collaboration-guide.zh-CN.md)。

## 常用阅读入口

- `AGENTS.md`：DSH 自动加载的通用项目主入口；`CLAUDE.md` 与它逐字一致，便于 DSH 去重并兼容 Claude。阶段与专题技能在 `.dsh/skills/`，由 DSH 目录发现并用 `skill` 工具加载，引擎适配入口也读取相同的主约束。
- `ACCESSIBILITY_MODDING_GUIDE.md`：通用读屏与键盘原则。
- `technical-reference.md`：Unity 加载器、Harmony 与语音边界。
- [IL2CPP 逆向与排错](il2cpp-reverse-engineering-guide.zh-CN.md)：类型索引、ISIL、资源、原生数据库、代理与现场诊断。
- [原生工程](native-engine-modding-guide.zh-CN.md)与[原生 UI／输入](native-ui-input-guide.zh-CN.md)：普通原生程序、随附工具、代理／ABI、旧控件、GFx 结算与 Helper。
- `state-management-guide.md`：多个模块争用输入时的归属。
- `distribution-guide.md`：白名单、发行说明与游戏更新。
- [交互形态指南](interaction-form-guide.zh-CN.md)、[Unity 实践经验](practice-lessons-unity.zh-CN.md)、[跨引擎实践经验](practice-lessons-cross-engine.zh-CN.md)与[人机协作与证据纪律](collaboration-guide.zh-CN.md)：设计、排错和协作参考。
- `git-github-guide.md`：源码提交与公开前的核对。
