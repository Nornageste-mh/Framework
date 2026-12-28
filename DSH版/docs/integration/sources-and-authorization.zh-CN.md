# 来源、授权与整合方式

## 中文主模板

本仓库基于 HappyStarfish／Accessibility-mod-template，原模板作者 Plueschyoda；模板现有中文规则是冲突裁决主依据。仓库许可及中文说明见根目录 LICENSE 与 LICENSE.zh-CN.md。

## Game Access Kit

- 作者：Pyrhame，Access Guild。
- 来源版本：0.1.0，首个测试版本。
- 本机原件：D:\game-access-kit-0.1.0\game-access-kit。
- 主页：https://www.patreon.com/c/AccessGuild 。
- 用户于本会话说明已获得作者授权，可以翻译、整理技能，方便中国开发者使用，并授权本次本地合并。
- 整合内容包括 7 个中文阶段技能、12 类 × 6 专题中文参考、Prism API 资料、项目记账方法和 3 个辅助脚本。
- 本版本为中文整理与技术审校版，合并重复原则并以中文主模板处理冲突，不声称逐字翻译或重新验证全部案例。
- 原许可的权利归属和限制不自动改成模板的 CC BY 4.0；中文整理的授权说明与原作者署名随相关内容保留，第三方库按自身许可。详见[原许可中文整理](game-access-kit-license.zh-CN.md)，完整复制模板时保留根目录 LICENSE.zh-CN.md。

## BackToTheDawnAccessibilityMod 工程经验

- 来源为同一工作区的 BackToTheDawnAccessibilityMod，用户要求审阅并将有价值的 IL2CPP 经验补充模板。
- 本次为方法整理与必要事实摘要，不复制源工程的游戏专用模块、私有逆向产物、资源、代理或转储，也不更改其许可或源文件。
- [分析与步骤](back-to-the-dawn-il2cpp.zh-CN.md)列出 14 类经验、成功／失败和冲突裁决，[35 件依据指纹](back-to-the-dawn-fingerprints.zh-CN.md)绑定本次读取版本。源项目的实机结果只按其原记录声明，本次未复跑。
- 新增指南与参考中的追加段落独立标明此来源，不并入 Game Access Kit 的 85 件翻译来源；官方工具文档链接就近保留。软件版本是案例记录，选型前核对当前所选发行版。

## 三个原生工程经验

- 来源为同一工作区的 NativeDragonAccessibility、GuJianAccessibilityMod 和 XuanYuanSword3AccessibilityMod；用户要求对照当前模板，缺少的经验直接整合。
- [18 项分析与五步方案](three-native-projects.zh-CN.md)记录覆盖程度、失败案例及中文主约束裁决，[40 件依据指纹](three-native-fingerprints.zh-CN.md)绑定已审阅版本；部分大型记录／源码采用定向读取，不宣称全仓库审计。
- 新增中文原生工具／加载、UI／输入指南、原生规则和证据样板，原生六专题的补充段落独立标明来源，不改变 Game Access Kit 的 85 件覆盖清单。
- 只整理方法和必要事实，没有复制游戏模块、完整伪代码／资源、专用认证／密钥、代理或补丁实现，也不更改源工程许可。用户对 Game Access Kit 的授权不扩展解释为这些工程或第三方的重新授权。
- 源工程保持只读；其工具运行、性能、玩家反馈与已验证场景仅属于原构建。本次未运行游戏／逆向，也不将案例软件版本当作当前推荐版本；官方加载器、ABI、管道、Lua 与 FFDec 说明就近链接。

## 路径对应

- 来源 `skills/<阶段>/SKILL.md` 对应模板 `.dsh/skills/<阶段>/SKILL.md`（DSH 版技能根；Codex 版仍在 `skills/<阶段>/`）。
- 来源 `skills/speech/prism-api.md` 对应同名中文 API 参考（DSH 版位于 `.dsh/skills/speech/prism-api.md`）。
- 来源 `references/engines/<家族>/<专题>.md` 对应模板同路径中文整理版。
- 来源项目 CLAUDE.md 与 NOTEBOOK.md 转为项目主入口、可选 Claude 兼容入口及统一状态指引；原整合新增的 `.agents` 路由入口在 DSH 版迁至 `.dsh/skills/`，保留完整技能内容与兼容元数据。
- 来源 find-game.ps1、detect-engine.ps1、get-prism.ps1 转为模板 Find-Game.ps1、Detect-GameEngine.ps1、Get-Prism.ps1，并记明实际修改。

## 验证与后续更新

来源案例的已验证只表示作者所述的原游戏和构建；未验证、假设和未知保留。工具版本、商店接口与 API 会变化，使用前查当前官方资料。整合检查仅证明文档、脚本和离线样板所覆盖的边界，不证明 12 类引擎都可运行。

原件指纹见 baseline-fingerprints.zh-CN.md；执行进度见 execution-status.zh-CN.md。原技能目录保留，不被本次修改。

## 2026-11-05 通用约束与专题技能

用户明确授权整理其持续提出的真实文本、生命周期、排障证据、图片口述与上下文身份、原生操作图标、个人配置及验收要求，并升级此通用模板。新增三个.agents专题技能及证据记录样板为本轮依据这些需求编写；不是Game Access Kit 0.1.0原件，也不改写其85件来源指纹／作者／许可。仅吸收通用方法，不携带来源游戏的人物、剧情、音源、内部接口、机器路径或特殊玩法授权。详见[升级范围](general-constraints-upgrade-20261105.zh-CN.md)。

## 2026-11-06 可见无障碍面板技能

用户要求依据已体验的可见／可朗读帮助、模块设置、音效试听与首次引导提炼通用技能，明确不直接移植原游戏UI，也不新增全项目强制要求。game-accessible-panels及其参考为本轮按需求编写，保留原模板来源／许可；不是Game Access Kit 0.1.0原件。未附来源游戏代码、人物、预设文案、按键或音源。详情见[范围与方案](accessible-panels-20261106.zh-CN.md)。

## 2026-12-28 旧 A11yFramework 整合

- 来源为本仓库 Git 历史的 A11yFramework（HEAD `87650ee`，作者 Nornageste-mh，MIT 许可）。用户要求把旧仓库优点整合进完整模板，冲突时以模板为准；不是整仓替换。
- 只改写并纳入可选 Windows 语音适配器、重读缓冲区和少量文档规则；后续按用户“只搬模板没有或更好的部分”的要求，把旧交互形态纪律、实践记录和协作指南的独有内容改写为新指南，并补充可行性、交互形态判定、测试问卷、玩家说明、第三方组件与声明样板，以及仍适用的暂存防护、IL2CPP、输入、标签、PowerShell 与 Git 条目。逐项来源与取舍见[旧框架整合记录](old-framework-integration.zh-CN.md)，MIT 许可全文见[旧框架许可记录](old-framework-license.txt)。
- 未复制旧仓库的说明文档全文、自动部署脚本、第三方二进制、游戏专用模板或反向工程资料；ZDSRAPI、NVDA 控制器客户端等仍由使用者按各自许可提供。旧仓库的实机结论只属于其原游戏与构建，本轮没有重跑。
- 新样板保留占位命名空间、英文代码注释和诊断、单所有者线程合约及模板的构建／部署分离；旧契约层、导航默认模式和周期性自动重试未进入模板。
