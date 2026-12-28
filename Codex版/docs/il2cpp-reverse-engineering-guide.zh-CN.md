# Unity IL2CPP：逆向取证与原生排错

本指南补充 [Unity 规则](engines/unity-rules.zh-CN.md)，以[中文主约束](project-rules.zh-CN.md)为准。适用于已确认 IL2CPP、常规签名与定向探针不足以解释目标行为的项目。官方源码或模组 API 能解决当前问题时，先使用它们。

经验来自 [BackToTheDawnAccessibilityMod 的审阅分析](integration/back-to-the-dawn-il2cpp.zh-CN.md)。源工程的工具成功／失败与玩家结果属于其特定构建；本次只整理资料与方法，没有复跑游戏。下文命令是待填写示例，不是模板自动执行的安装或逆向脚本。

## 一、按问题选择下一件产物

- 不知道真实程序、架构与 Unity／元数据版本：查文件、PE、版本资源与本轮加载日志，建立构建指纹。
- 不知道类型、字段和方法签名：用 Il2CppDumper 建索引，必要时由其它解析器交叉核对。
- 不知道方法的分支、调用和状态赋值：先检查恢复 IL 的质量；没有可用方法体时读 Cpp2IL ISIL，再查少量原生函数。
- 不知道窗口布局、文本控件、输入绑定与资源引用：查 AssetRipper 导出的相关预制体／资源，随后与活动实例核对。
- 不知道真实调用先后、当前 owner、对象何时就绪：使用默认禁用、一次只启用一个问题的定向运行探针。
- 进程原生崩溃：保留本轮异常资料，用 CDB／WinDbg 核对上下文、模块、堆栈和实际指令。
- 进程卡死但未退出：先查本轮日志和原生控制状态；必要时安排有时限的只读现场调试。

每轮先写一个可被证伪的问题，例如“这次返回是否绕过了建列表方法”，不要以“完整恢复原始源码”为完成目标。在[证据记录样板](../templates/shared/il2cpp-evidence.md.template)中登记依据，在项目唯一状态文件中只保存摘要、链接与下一步。

## 二、固定输入、版本和运行清单

先记录真实程序、PE 架构、Unity 版本的来源、元数据版本的来源，以及 `GameAssembly.dll` 与 `global-metadata.dat` 的 SHA-256。`globalgamemanagers`、UnityPlayer 和其它文件按所选工具需要收集；不默认复制整款游戏。

输入保存在本机忽略的 `reverse/inputs/<构建标识>/`，工具产物按工具／版本／本轮标识分目录。复制前后核对来源与副本哈希；来源变化则本轮作废，不能混用更新前的二进制和更新后的元数据。旧输入、旧成功产物和失败日志不原地覆盖。

每轮清单写明工具版本、包／可执行文件哈希、配置、完整参数、工作目录、输入指纹、开始／结束时间、退出码、实际产物及质量检查。退出码为零只是命令层证据，还要核对预期文件、数量和抽查内容。日志可能写在工具安装目录，按实际位置收集。

源码工作区、游戏部署目录和工具安装目录分开。使用现有工具，不由资料整理任务隐式安装；Ghidra 所需 JDK 按所选发行版核实，临时环境设置限于子进程或在 finally 恢复，不改全局 JAVA_HOME。耗时工具异步运行并持续报告实际进度，不因长时间无输出就重复启动同一任务。

## 三、类型索引与恢复质量

### Il2CppDumper

优先得到类型／字段／签名、`dump.cs`、`script.json` 与需要的结构信息。DummyDll 方便 ILSpy 查看类型，不能当作真实游戏方法体；官方说明也将代码恢复排除在其 DLL 恢复能力之外。[Il2CppDumper 官方说明](https://github.com/Perfare/Il2CppDumper)

来源工程 6.7.46 的调用形式如下；使用其它版本前核对其帮助与配置：

```powershell
& $DumperPath $BinarySnapshot $MetadataSnapshot $FreshOutput
```

检查预期的 `dump.cs`、方法索引和日志。若工具从安装目录读取 `config.json`，优先准备本轮独立工具副本／配置；必须修改共享配置时保存原始字节、禁止并发修改、在 finally 恢复，不能只恢复部分字段或改变全局默认。

### Cpp2IL 与 ILSpy

先在 ILSpy 抽查当前功能的几个方法：是否仍为空体、默认值、`throw null`，是否有可信的分支、调用和赋值。抽查通过也只说明该方法，不代表所有程序集完整恢复。

来源工程的 `dll_il_recovery` 两个抽查类型仍为空桩，转而利用 ISIL 调查控制流。Cpp2IL 官方说明区分输出格式与处理层，并说明 ISIL 的作用；参数会随发行版改变。[Cpp2IL 官方说明](https://github.com/SamboyCoding/Cpp2IL)

以下是来源 2022.1.0-pre-release.21 的 ISIL 调用形式，变量须填入已核验路径；先查看所选版本是否提供该输出格式：

```powershell
& $Cpp2ILPath --game-path $SnapshotRoot --exe-name $ExeBaseName `
    --output-as isil --output-to $FreshIsilOutput --low-memory-mode
```

用 rg 在当前类型及直接调用者范围查询调用、赋值和分支，保留方法与行号。间接调用、虚调用、编译优化和无法解析的目标单独标未知；ISIL、伪 C 和恢复 IL 都是分析结果，不能视为完整原始源码，更不能恢复被丢弃的注释。

### Il2CppInspector 等独立解析器

它可以作为结构核对与脚手架候选；是否适用由本轮结构校验决定。[Il2CppInspector 官方仓库](https://github.com/djkaty/Il2CppInspector)

来源工程的 Inspector 与 Dumper 对 CodeRegistration 定位相差 8 字节，Inspector 校验失败。保留各自版本、输入、候选位置与错误；返回已通过校验的类型索引，用原生字节和运行证据解决当前问题。不能套用“加 8 字节”的修复，也不能用多数工具一致代替布局验证。

## 四、Ghidra：一次建库，按问题继续分析

### 首次导入

把匹配输入指纹的二进制导入新的私有 Ghidra 项目，核对 PE 处理器、位数、ImageBase 与内存块。只有当前问题确实需要时才做完整分析，预先设定时间与 CPU 预算；保存数据库、分析状态和日志，部分超时不标记全量成功。

```powershell
& $HeadlessPath $ProjectDirectory $ProjectName `
    -import $BinarySnapshot -analysisTimeoutPerFile $AnalysisBudgetSeconds `
    -max-cpu $CpuLimit -log $RunLog -scriptlog $ScriptLog
```

来源工程首次完整导入约 56 分钟，但这个耗时不是新项目的预算或兼容保证。官方提供 `-import`、`-process`、`-noanalysis` 和脚本参数接口。[Ghidra 无界面使用说明](https://github.com/NationalSecurityAgency/ghidra/blob/master/Ghidra/RuntimeScripts/support/analyzeHeadlessREADME.md)

### 符号标注与地址口径

导入 `script.json` 前先核对其中 Address 的含义及版本：是 RVA、基于首选 ImageBase 的 VA，还是文件偏移。用数个已知方法与 `dump.cs`、原始指令和内存块交叉验证，不能看到数值就统一加 ImageBase。

- Ghidra 地址：本项目 ImageBase 加已确认 RVA。
- 运行时地址：本轮实际加载基址加 RVA，不能照搬静态 VA；ASLR 后基址可能改变。
- 文件偏移：对落在节原始数据范围内的 RVA，由节表换算为 `PointerToRawData + (RVA - VirtualAddress)`；未映射的区域不能套该公式。

RVA、VA 和文件位置的区别见 [Microsoft PE 格式说明](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format)。游戏更新、数据库重设基址或输入指纹变化后重新核对。

按地址建立别名集合，保留原始方法名称、完整签名和所有关联类型；主标签只是显示名称。来源脚本以唯一地址去重，通用流程不能因此丢掉其它方法别名。标签在内存范围内不等于它已经是可挂钩的真实入口。

### 后续定向导出

复用已保存数据库，先关闭占用它的其它会话。只标注和导出当前问题需要的函数、调用者或少量交叉引用。以下展示已有、经核验脚本的调用接口；模板没有预置游戏地址或该导出脚本，脚本参数按其真实定义填写：

```powershell
& $HeadlessPath $ProjectDirectory $ProjectName `
    -process $ProgramName -noanalysis -scriptPath $ProjectScriptDirectory `
    -postScript $ReviewedScript $ReviewedScriptArgument `
    -log $RunLog -scriptlog $ScriptLog
```

`-noanalysis` 跳过自动分析，不表示不能保存标签或脚本修改。需要修改函数边界时先保留数据库备份，确认机器指令、真实入口、已有函数和 thunk；不要仅因某地址没有函数就自动 createFunction。每函数设置超时，记录不存在、边界不明、反编译失败与成功结果，失败不生成看似完整的伪代码。

同一输入可持续复用数据库；更新后的二进制建立新项目或明确迁移记录，不能沿用旧 RVA。

## 五、资源、文字与输入的交叉取证

AssetRipper 用于查相关场景、预制体、序列化字段和资源引用；输出仍是本机私有游戏资料。[AssetRipper 官方仓库](https://github.com/AssetRipper/AssetRipper)

先定位目标页面所需资源，已有全量导出则按索引查询，不为每个模块重复导出。空列表、空文本、缺省高亮或示例正文可能在 Awake、Start、协程或显示回调中重建；预制体没有值不等于运行时没有内容，存在样例也不等于当前玩家看到它。

按“资源位置 → 写入方法／调用链 → 就绪事件 → 活动实例当前值”建立证据。区别创建、显示、动画完成、输入启用和父窗口返回；同一窗口复用于多个业务模式时各核对一次，不仅监听首次建列表。正式输出读取当前本地化文字，不朗读内部类型、资源键或预制体样例。

输入调查同时检查 InputAction／InputManager 资源、动态注册和直接调用。ISIL 中可定向搜索 `Input.GetKey*`、`GetButton*`、`GetAxis*` 与 Keyboard 调用，并保留所属方法与上下文。还要查模式门控、启用状态、重绑定和当前模态 owner。一个绑定出现、一个查询无命中或方法名像 Submit，都不足以证明按键有效或无冲突。

浏览只改变焦点与朗读；显式确认调用原生动作，计数应为一次。保留原生条件、节流、取消与控制权链，不能把“暂时不可点击”的短节流字段当成购买或业务限制。

## 六、代理、委托与原生挂钩

### 编译引用的来源链

BepInEx IL2CPP 首次运行会生成所需文件，具体目录与生成日志按选定包确认。[BepInEx 官方安装说明](https://docs.bepinex.dev/master/articles/user_guide/installation/unity_il2cpp.html)

将游戏二进制／元数据指纹、加载器包与运行时版本、生成日志、本轮 interop 和 Unity 库哈希关联。分别保存 Dumper DummyDll、Cpp2IL 恢复产物与运行时 interop，不混成一个引用目录；构建只引用当前游戏所需且相互匹配的程序集。Il2Cppmscorlib 与托管运行时基础库的类型也不自动等价。

编译框架由当前加载器要求决定，不能把源工程的 net6.0 固定为全部 IL2CPP 项目的框架。代理生成成功和类型可编译不证明原生调用安全；interop、cache、Unity 库和游戏程序集均排除在模组发行包之外。

项目文件显式列出当前游戏实际使用的代理程序集，不使用通配；核对生成文件非空，记录生成代次、日期与 `Il2CppInterop.Runtime.dll` 等运行时文件的版本／指纹配对。代理或运行时版本不匹配可能在运行期才失败，不能仅凭编译通过确认。代理、生成缓存、游戏程序集与 Unity 库仍排除在发行包外。

### 包装对象、入口与数组

- `Il2CppInterop` 返回的可能是包装对象而非真实托管子类；对 Unity 派生组件直接使用 `is`／`as` 判断可能得到 `false` 或 `null`，导致控件扫描静默得到零个结果。按当前 SDK 使用 `TryCast<T>()` 或已核实的转换方式，把转换失败当作未知或缺失记录；转换成功后仍按真实 owner、生命周期和当前状态核验。
- 需要原生方法回填数组时，普通托管数组参数可能被复制，方法返回成功但调用方读到的仍是默认值（例如坐标数组全零）。使用当前 SDK 的 `Il2CppStructArray<T>` 或已验证缓冲区，并核对返回值、长度与对象生命周期。
- 查找对象优先基于已核实的游戏类型、组件和当前实例关系，不靠猜 `GameObject.Find("…")` 路径或对象名；引用解析按当前构建惰性核对，类型缺失或场景变化时只让对应功能停用并记录诊断，不拖垮整个模组。
- `BaseUnityPlugin`、`Awake` 等 Mono 入口不适用于 IL2CPP。按 `BasePlugin.Load` 接入；确需帧回调时只在当前 SDK 已验证的 `MonoBehaviour` 生命周期中处理，不默认创建逐帧扫描。语音后端在加载早期可能尚未就绪，初始化失败要显式记录并按当前策略决定是否由已核实的生命周期或玩家动作触发，不静默循环重试。

### 委托与 ABI

注册前核对完整签名、参数布局与封送方式、调用约定、线程、实例／静态和注册／注销生命周期。托管签名不能直接当作原始原生 ABI；隐藏参数、泛型共享和包装层按所选运行时核实。托管委托保持强引用，直到原生注销完成，清理时避免原生继续回调已释放对象。

源工程最初向原生注册 `Action<InputAction.CallbackContext>` 时发生不可直接封送参数异常，后续初始化没有完成。应记录具体注册失败与当前 SDK，再选择该 SDK 支持的桥接或已经验证的其它事件。不能泛化为禁止所有 CallbackContext，也不能跳过异常假装输入已经就绪。

### 地址别名与短函数

挂钩前检查完整签名、同地址方法集合、入口字节、已有补丁、调用点与 detour 库能力。共享地址可能接收其它类实例；仅有方法名或能注册 Harmony 不证明 `__instance` 是目标页面。极短函数、空体、尾跳 thunk 或折叠入口，优先改挂已验证的专属调用者／就绪事件，不把 Prefix 改成 Postfix 当作必然修复。

源工程将一个多类共用的 AnimationEnd 入口误当专属窗口回调，随后访问错误实例导致崩溃；另一个 14 字节函数的补丁跳板把分支落点搬到相邻指令中间。两者原因不同，处理时区分错误 owner 与原生指令重定位。普通 try/catch 不能证明原生访问或跳板安全。

### 对象、就绪与输入成本

不同 IL2CPP 包装对象可能指向同一原生实例；不要仅用托管 ReferenceEquals 判身份。Pointer 或 Unity GetInstanceID 只能在已确认、有效的实例生命周期内用于比较，地址和 ID 都可能在销毁后被复用；结合页面、本轮代数、活动状态和当前列表成员关系判断，关闭／读档／切场景后清理并重新取得对象。

延后读取由已证实的就绪事件触发，并绑定 owner 与本轮代数，失活或玩家已经导航时取消过期任务；不以固定睡眠或持续扫描掩盖时序未知。页面首次自动焦点、动作结果和返回信息排队；玩家主动浏览才打断，不让自动焦点截掉刚获得的信息。

多个模块确实共享频繁输入回调时，保留一个最小派发入口，先过滤当前模组动作与 owner，再调用对应模块；闲置模块不遍历文本，不记录无关的每次鼠标事件。输入边沿处理只服务当前按键，不扩展为后台状态扫描；状态轮询继续遵守授权与不小于 300 ms 的下限。

## 七、崩溃：WER 与 CDB／WinDbg

### 先保存可归属的现场

记录本轮时间、游戏与模组 DLL 指纹、动作、加载日志、Windows 异常码和实际部署清单。先区分托管异常、`0xC0000005` 访问异常和 `0xC00000FD` 栈溢出；相同异常码不意味着相同根因。

已有转储优先分析；确需启用 WER LocalDumps 时按单个程序安排路径、类型、数量／空间预算，先保存原有配置并写明恢复步骤，不长期影响其它程序。该配置会写 Windows 注册表，属于现场调试范围，不能由只读资料任务隐式启用。[Microsoft WER 转储说明](https://learn.microsoft.com/en-us/windows/win32/wer/collecting-user-mode-dumps)

完整转储可能很大，包含游戏与个人内存资料，保存在忽略目录；文本摘要只保留定位必要部分。删除按已确认的保留安排执行，保留分析摘要和指纹，不因为模板案例删除过转储就自动删除新现场。

### 从异常上下文关联到原生指令

使用现有 CDB 打开转储，或在 WinDbg 中打开同一文件；匹配系统、游戏二进制与自己构建的 PDB。没有游戏 PDB 时保留模块加 RVA，不虚构游戏源码行号。命令接口见 [Microsoft 转储分析说明](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/analyzing-a-user-mode-dump-file)。

```powershell
& $CdbPath -z $DumpPath
```

在调试器中先收集异常与模块信息：

```text
!analyze -v
.ecxr
k
lm
```

`.ecxr` 仅用于具有异常上下文的转储；若上下文或内存缺失就记录限制，不能套到普通活进程快照。[异常上下文命令说明](https://learn.microsoft.com/en-us/windows-hardware/drivers/debuggercmds/-ecxr--display-exception-context-record-)

将故障／返回地址减本轮模块基址，得到匹配版本的 RVA，再查 ISIL 或 Ghidra 的调用关系。对可疑入口用 `u` 查看实际内存指令，并与干净快照比较；核对跳板分支的实际目标、指令边界和相邻函数，不只看伪 C。调试器无法访问的区域不以零值代替。

Event Viewer 写出的 `coreclr.dll` 可能只是最终报告致命错误的位置；先沿故障线程、原生调用和模组补丁查证。栈溢出还要找重复调用链，不能因为移除一次探针后成功启动就断言根因。

一轮只撤去或替换一个有证据的挂钩，比较无探针／有探针与干净／候选版本；移除临时探针后回归正式模组。玩家一次不再崩溃记为本轮结果，长时间稳定和未覆盖场景继续保留未知。

## 八、卡死：只读现场与控制权链

先确认进程、页面、日志时间和本轮动作。必要时选择 CDB 非侵入方式，使用明确 PID；它会暂停目标线程来读取现场，所以要告知暂停、限时完成、不能描述为完全不影响游戏。[Microsoft 非侵入调试说明](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/noninvasive-debugging--user-mode-)

```powershell
& $CdbPath -pv -p $TargetProcessId
```

本轮只读已经由元数据、原生代码和当前对象链证明的字段；分别核对输入锁、模态锁、谈话状态、动作队列、导航等待与控制判定。没有可靠字段布局或当前对象地址时停止该读取，不能猜偏移，也不调用函数或改内存“试一下”。

读取结束执行 `.detach`，确认目标脱离调试后再退出调试器，避免把终止目标当成结束诊断。[Microsoft 脱离调试说明](https://learn.microsoft.com/en-us/windows-hardware/drivers/debuggercmds/-detach--detach-from-process-)

源工程清空动作队列后仍卡死，现场显示谈话状态阻止控制；原生结束谈话路径使控制恢复，但交互仍反复失败。后续定向异常记录发现待交互对象过期，与当前目标不一致；在已证明的角色点击入口同步后，源项目记录玩家初步确认成功，普通左键等仍无独立样本。控制恢复、业务成功和根因修复分别验证，不能把“能移动了”当作原始异常已解决。

沿控制判定查未完成的正常结束步骤，也沿原生条件链核对当前目标、待处理目标和业务上下文。不复制该游戏字段值，不在任意异常后强制清队列／解锁或改目标。恢复动作须在游戏允许线程，经当前证据和正常结束语义验证；目标修正限于已证明的入口与条件。记录旧状态由何处产生，尚无证据时保留未知。

## 九、探针、性能与完成门槛

探针默认禁用，按当前功能启用，和正式模组分开打包；运行前写好问题、触发操作、预期前后状态、停止条件和日志位置。原生挂钩即使只写日志也可能改变时序或跳板，必须有无探针对照；吞异常、修改原方法返回值的探针不能当作纯观察证据。

日志校验绑定本轮会话、进程、当前候选 DLL 与时间区间，检查事件先后、owner、焦点前后和业务动作计数。不能读整份跨会话旧日志，只靠几个标记出现就宣布通过；语音 API 返回成功也不等于玩家听到正确内容。

性能调查记录输入事件次数、命中过滤比例、回调／文本读取耗时、输入到朗读提交的延迟、日志写入量和测试时长，比较相同场景的基线与候选。没有时间或采样数据的日志行数不能推算毫秒，也不能凭挂钩数量下降宣称实测提升。

每轮至少区分静态分析、构建、部署、探针日志、玩家任务与稳定性。记录真实支持的页面／入口／键位，保留未覆盖重进、弹窗、快速连按、读档或长时间运行。工具失败、候选修复和未复测结论同样写入证据；更新唯一状态后，Codex 从该记录继续，不重复已经完成的全量逆向。
