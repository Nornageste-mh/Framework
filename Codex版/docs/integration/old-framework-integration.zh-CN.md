# 旧 A11yFramework 经验整合记录

记录日期：2026-12-28。整合目标是把旧仓库 A11yFramework 中经过实践的具体能力带入本中文模板，同时保留模板在真实文本、生命周期、输入边界、语音归属、性能、验证与文档分工上的约束。旧仓库和模板冲突时以模板为准，不整仓替换，也不把旧仓库的目录结构或契约层变成新模板的必需部分。

## 来源与授权

- 旧仓库来源为本仓库 Git 历史 `87650ee` 的 A11yFramework，作者 Nornageste-mh，原许可为 MIT；原仓库地址为 `https://github.com/Nornageste-mh/Framework.git`。核对使用只读工作树 `D:\AppData\Local\Temp\opencode\old-framework`，没有改动旧提交。
- 旧仓库 `NOTICE.md` 中署名是请求而非 MIT 的附加条件；本轮仍保留来源、作者、许可和修改说明。
- 改编代码的 MIT 许可全文及修改声明在 [A11yFramework 许可记录](old-framework-license.txt)。涉及的样板文件头部也注明作者、许可和已作修改，不声称是原作者版本或其机器上的验证结果。
- 未复制旧仓库的第三方二进制、许可目录、游戏专用模板、探针、反编译或逆向资料，也未复制其说明文档全文。

## 保留并改写的具体能力

- **可选 Windows 直接语音适配器**：保留争渡 ZDSRAPI 的实际使用经验，包括安装目录／注册表候选、32／64 位文件名、版本不匹配时有限换候选、`GetSpeakState` 可用性判据（状态 3 或 4）而不是只看 `Speak()` 返回 0、可选点显导出和返回码诊断。
- **SAPI5 直连样板**：保留不依赖 Mono COM 延迟绑定的做法，通过 `CoCreateInstance`、`ISpVoice` vtable 槽位和 `SPF_ASYNC`／`SPF_PURGEBEFORESPEAK` 调用系统语音，并明确它不等于玩家读屏器语音。
- **NVDA 直连样板**：保留控制器客户端的运行探测、朗读和停止，补入不得与 Tolk 重复部署同名客户端的边界说明。
- **玩家重读缓冲区**：保留“所有玩家可能想重听的内容都进入缓冲、临时选项用成对 `Push`／`Drop` 且标签不匹配时不撤掉新内容、重读绕过业务去重并直接打断”的规则，改为可选、通过回调输出的 `ReplayBuffer`。适配时把 `Push` 的临时内容与普通历史分开：旧 `Repeat.Push` 同时写入历史，`Drop` 后仍可能重读已关闭的选项；新样板修正为 `Drop` 后回到上一句普通台词。
- **发布核对经验**：在发布指南补入加载器版本号必须合法且与项目文件／标签／压缩包一致、不要留下无说明孤儿标签、PowerShell 5.1 `Compress-Archive` 可能生成反斜杠路径因而需要核对压缩包条目等要点；另补归档工具假成功时核对非零产物与条目下限，没有移植旧自动发布脚本。
- **Unity 热键与输入经验**：在 Unity 专有规则补入纯数字 `KeyCode` 解析陷阱、符号键显式映射、未写修饰键时不匹配额外按住的修饰键、合成输入重复按下沿的闩锁，以及全机键状态读取只在确实无法获得焦点且有证据和范围授权时采用。
- **提交前暂存检查**：在模板的 `Test-StagedGameCode.ps1` 补入旧检查中的临时提交信息文件名、二进制／归档／运行转储扩展名、嵌套私有目录和运行诊断目录拦截；继续直接读取 Git 暂存区内容而不读未暂存工作区。没有移植旧仓库的默认模式键具体检查，也不要求全仓库 `.ps1` 都带 BOM；模板默认 PowerShell 7，旧 PowerShell 5.1 编码与续行陷阱只写入兼容说明。
- **第三方组件与声明**：新增发行包可用的第三方组件与声明样板，吸收旧 `NOTICE.md` 与 `docs/licenses.md` 中“自有许可与第三方许可分开、按当前包实际组件逐项列版本／许可／权利人／来源／许可文本／修改说明、随包与玩家自备分开、不随包工具与游戏内容单列、非官方声明与风险提示”的结构；不复制旧仓库具体组件表、游戏名称、第三方许可全文或 `licenses/` 内容目录，也不把模板当法律意见。
- **旧陷阱清单补遗**：把旧流水线中模板仍缺的 IL2CPP 包装对象不能用 `is`／`as` 判派生类型、原生回填数组需用 IL2CPP 数组类型、按类型而非猜对象名查找、`BasePlugin.Load` 与 Mono 入口区别、代理显式引用非通配与运行时配对写入 IL2CPP 指南；把 Input System 唯一启用时旧 `Input.GetKey*` 静默失效、`EventSystem.sendNavigationEvents` 逐作判定、隐藏界面树的返回路径、失活子树标签与占位串、世界坐标与屏幕像素、忽略大小写键重复、`NameAlias` 静态初始化异常、有界心跳诊断、探针只记形状与阴性结果、自动合成输入只作经授权验证辅助、用户覆盖表只写差异、PowerShell 5.1 注释末尾全角标点被当续行符等写入 Unity／跨引擎实践摘编和 Git 指南。

## 文档搬入：只取模板缺少或更完整的部分

用户要求部分文档可以搬入，但只搬模板没有的或比模板更好的部分。本轮没有整本照搬旧 README、SKILL、80KB 流水线或三份协作指南，而是按模板主规范重写其独有内容：

- `docs/interaction-form-guide.zh-CN.md` 与 `templates/shared/interaction-form-check.md.template`：模板此前只有分散的原生输入和菜单原则，缺少可判定的 A／B／C 交互路线、七项检查、反模式自查与逐界面 P0 判定表。改写时保留原纪律的核心，补入模板允许的独立可见面板例外、合成输入仅在证据和授权充分时采用的边界，以及模板证据等级。
- `templates/shared/feasibility.md.template`：补足调查阶段产物骨架，吸收旧可行性模板的公开资料检索、测试便捷通道、真实文本统计、运行时入口、最贵三处、范围与复现；改为跨引擎通用表述，不要求固定逆向工具或强制统计项。
- `templates/shared/test-questionnaire.md.template`：模板此前没有完整玩家验收问卷；保留旧模板“关闭模组时游戏行为不变”的硬要求、交互形态验收、选项重读、稳定性与反馈隐私，改为不绑定 BepInEx／NVDA／SAPI／Tab 或特定游戏的通用条目。
- `templates/player-docs/` 的 README 与安装说明／常见问题样板：旧玩家文档结构更完整，但原文件写死 BepInEx、NVDA／SAPI、默认后端行为和特定安装路径；新样板只保留问题组织和玩家沟通结构，要求所有版本、读屏器、语言、后端、按键和限制按当前项目实测填写，日志含游戏原文时私下发送。
- `docs/practice-lessons-unity.zh-CN.md`：摘编第 4–7 作的 UI Toolkit、Harmony 静默失败、朗读队列与重读、现实时间等待、启动打包、性能、测试与平台层升级经验；保留现象与排错方法，把定时重扫、自动点击、固定延时、全局读键等与模板冲突的做法标为旧做法并注明不默认采用。
- `docs/practice-lessons-cross-engine.zh-CN.md`：摘编第 8–10 作的不加载插件引擎、DirectInput／坐标界面、脚本运行时初始化顺序、双进程反例与可回收方法；保留各案例验证强度差异，不把自检或源码记录写成实机结论。
- `docs/collaboration-guide.zh-CN.md`：合并旧三份协作指南的分工、不可外包事项、证据格式、审计与修改分离、三条底线和工作节奏，接入模板证据等级与文档分工。

旧发布治理公约的要点已并入 `docs/distribution-guide.md`，未另建重复规则文件；旧安装说明和常见问题的具体游戏路径、默认读屏器、后端固定话术没有照搬，玩家样板只保留可填写骨架并在文件头保留 MIT 来源声明。旧交互纪律中“绝不走合成输入”“普通画面不得有任何新增可见元素”等绝对表述与模板已许可的面板技能或经授权的输入路线冲突，按模板限定范围后纳入。旧流水线中的 P0–P8 编号、G1–G77 全文和平台层契约没有搬入，避免与模板七阶段、技能和主规范形成第二套规则；其中可脱离旧框架的排错检查点已分散写入交互形态、可行性和实践摘编。

## 与模板冲突而未纳入的内容

- 旧 `platform/UiNav.cs` 的导航模式与默认行为没有带入。模板要求先从当前游戏证据确定焦点、页面归属和原生输入路径，不能把旧交互模式当作通用默认。
- 旧 `contract/A11yHost.cs` 的旧契约层及对旧的 `A11yHost`／`Plugin` 命名的依赖没有带入。模板项目通过自身入口、模块文档和可选 `ScreenReader` 接线，不要求复制整套旧框架。
- 旧 `Speech.cs` 的多后端默认优先级、定时重扫和定时恢复链没有带入。模板保留 Tolk 与可选 Prism，新增适配器各为单路线起点；后端初始化、输出、停止和释放都在 `SpeechQueue` 的单一所有者线程上，初次探测只在已核实的生命周期或玩家触发点执行，失败后不默认定时重试。
- 旧 `Repeat` 直接绕过应用队列调用原生语音的方式没有照搬。`ReplayBuffer` 保留重读的打断和绕过业务去重语义，但输出回调通常接到 `ScreenReader.Say`／`SpeechQueue`，不绕开模板的语音所有者线程。
- 旧 `GlobalKeys` 的默认全机键状态读取和逐帧热键检查没有带入；只保留经证据与授权后才可讨论的边界提示。
- 旧自动部署、构建后复制、自动生成整个项目、静态 `lint_repeat` 脚本和 ZDSR 桩自测没有直接复制。模板已有自己的构建／部署分离、文件清单和离线整合检查；旧脚本中的检查思路只提炼为与模板一致的规则。
- 旧仓库 `templates/game` 等游戏专用样板、`templates/probe` 与 `probe/` 下的游戏专用探针和自动运行／截图脚本没有纳入；这些文件绑定旧框架类型、固定等待、自动启动、真实按键注入和具体游戏环境，只把“探针默认只记结构／长度、原文证据留在私密位置、保留阴性结果”的方法提炼为文档。旧的自动发布、压缩和生成脚本仍不纳入；其可通用的暂存、版本、归档路径和产物检查已分别进入暂存守卫、发布指南和实践摘编。旧 `licenses/` 下的第三方许可全文与作品通知范例不复制，避免与当前模板实际依赖混淆。

## 文件映射

- `templates/speech/windows/Zdsr.cs.template`：由旧 `platform/Zdsr.cs` 改写，保留候选探测、状态判据、版本不匹配换候选和点显导出；去除锁、定时重扫与旧日志依赖。
- `templates/speech/windows/Sapi.cs.template`：由旧 `platform/Sapi.cs` 改写，保留 COM 直连、vtable、异步与打断标志；改为返回诊断和显式所有者线程生命周期。
- `templates/speech/windows/Nvda.cs.template`：由旧 `platform/Nvda.cs` 改写，保留控制器客户端调用；去除 Unity 计时器恢复逻辑。
- `templates/speech/windows/ScreenReader.cs.template`：按模板 `SpeechQueue` 接口改写旧 `platform/Speech.cs` 的包装方式，展示单路线接线；不含自动多后端选择。
- `templates/shared/ReplayBuffer.cs.template`：由旧 `platform/Repeat.cs` 改写，改为构造函数注入输出回调和可配置历史长度，并将临时优先项移出普通历史以修正过期选项仍可被重读的问题。
- `templates/speech/windows/README.zh-CN.md` 与 `docs/speech/windows-native.zh-CN.md`：整理适配器选用、线程、编码、恢复、验证和第三方许可边界。
- `docs/speech/replay-buffer.zh-CN.md`：整理重读缓冲的规则、与模板单一语音出口的关系及验收要点。
- `docs/distribution-guide.md`、`docs/engines/unity-rules.zh-CN.md` 与 `skills/speech/SKILL.md`：仅补入与现有模板规则一致的摘要、注意事项和入口链接；发布指南另引用第三方组件与声明样板、归档产物核对。
- `templates/player-docs/third-party-notices.md.template`：由旧 `NOTICE.md` 与 `docs/licenses.md` 的通用结构改写，保留 MIT 来源声明，供项目根目录或发行包按实际组件填写。
- `scripts/hooks/Test-StagedGameCode.ps1`：由旧 `build/check-staged.ps1.template` 的通用暂存防护思路改写，保留暂存区内容检查，去除硬编码游戏目录、旧模式键规则和全仓库 BOM 要求。
- `docs/il2cpp-reverse-engineering-guide.zh-CN.md` 与 `templates/bepinex-il2cpp/README.zh-CN.md`：补入旧 IL2CPP 静默失败项目，去除旧框架类型名和默认扫描做法。
- `docs/practice-lessons-unity.zh-CN.md`、`docs/practice-lessons-cross-engine.zh-CN.md`、`docs/git-github-guide.md`：补入旧陷阱清单中仍适用的输入、标签、可见性、配置、诊断、PowerShell 兼容和 Git 治理条目。
- `docs/interaction-form-guide.zh-CN.md` 与 `templates/shared/interaction-form-check.md.template`：由旧 `docs/交互形态纪律.md`、`docs/templates/交互形态判定.md` 改写并接入模板例外与证据等级。
- `templates/shared/feasibility.md.template`：由旧 `docs/templates/无障碍可行性验证.md` 改写，跨引擎并接入真实文本、证据等级和测试通道边界。
- `templates/shared/test-questionnaire.md.template`：由旧 `docs/templates/测试问卷.md` 改写，去除具体加载器、读屏器、按键和固定游戏段落，保留硬回归要求和反馈隐私。
- `templates/player-docs/README.zh-CN.md`、`install-guide.zh-CN.md.template`、`faq.zh-CN.md.template`：由旧 `docs/templates/安装说明.md` 与 `常见问题.md` 改写，去除写死的后端和加载器默认假设。
- `docs/practice-lessons-unity.zh-CN.md` 与 `docs/practice-lessons-cross-engine.zh-CN.md`：由旧第 4–7 作、第 8–10 作实践记录摘编，标明旧结果未复验及与模板冲突的旧做法。
- `docs/collaboration-guide.zh-CN.md`：由旧三份协作指南合并改写，保留不可外包事项、证据格式、审计修改分离和三条底线。
- `AGENTS.md`、`README.md`、`docs/setup-guide.md`、`docs/workflow.zh-CN.md`、`docs/distribution-guide.md`、`templates/README.zh-CN.md`、`skills/game-recon/SKILL.md` 与 `skills/screen-text/SKILL.md`：接入上述指南和样板的入口、调查／验收时机与发行说明引用。

## 冲突裁决原则

1. 玩家真实听到的内容、目标文本和验证记录不能由内部字段名、旧模板命名或诊断英文代替。
2. 自动恢复、后台探测和全机输入读取都可能越过模板的请求边界；没有当前游戏证据、停止条件和授权时不默认采用。
3. 任何直接原生语音调用仍归属唯一语音所有者线程；新增适配器不能恢复多线程直接调用或绕开队列。
4. 构建、部署和发布仍分开；新增检查只核对本地源码、配置和压缩包边界，不自动写入游戏目录。
5. 官方或旧项目记录的实机结果只属于其原环境。本轮只在本机做离线检查和样板编译，未运行游戏、真实读屏器或 ZDSRAPI／NVDA／SAPI 调用。

## 验证边界

本轮可验证的是：模板整合检查、本地链接与中文正文扫描、新增 C# 样板的离线编译、可选重读缓冲行为的离线验证，以及这种检查自身不调用原生 DLL。不得据此声称争渡／NVDA／SAPI 在某个游戏或系统上已经可用；DLL 部署、读屏器版本、玩家权限、实际听感、阻塞停止、重启恢复和退出清理都必须在目标项目按对应等级验证。旧仓库中的实机经验作为设计依据保留，但没有在本轮重跑。
