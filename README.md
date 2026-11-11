# A11yFramework

> **视觉小说的读屏无障碍补丁：可复用的平台层（L1）与契约层（L2）。**
>
> 从三个已发布的补丁（BelfryForAccessibility / TheNOexistenceNForAccessibility /
> TransparentHerForAccessibility）逆向固化而来，并用第 4–7 作
> （aliya / justlilith / manosaba / MeiKong）的实战校正。目标只有一个：
> **下一个补丁从第 0 天起，把平台层从「重写」变成「拷贝」**，
> 把工期集中到真正逐作不同的两件事 —— **文本清洗** 与 **补丁点挂载**。
>
> 设计依据与证据基础：`docs/无障碍补丁流水线.md`
> 第 4–7 作的逐作细节与证据：`docs/实践仓库经验-第4至7作.md`
> 第 8–10 作（KiriKiri Z / Ren'Py / NVDA 双进程）的逐作细节：`docs/实践仓库经验-第8至10作.md`
> 协作规范按读者分轨：`docs/协作指南-与AI协作的人类.md` / `docs/协作指南-独立人类开发者.md` / `docs/协作指南-AI开发者.md`
> 发布治理公约：`docs/发布治理公约.md`
> 交互形态（第 0 条纪律）与逐作判定模板：`docs/交互形态纪律.md`、`docs/templates/交互形态判定.md`

> **免责声明**：本项目是非官方、非营利的第三方无障碍工具，与任何游戏开发商、发行商、
> 版权方均无隶属、合作、授权或背书关系。本仓库不含任何游戏资源、剧本原文与反编译产物
> （方法名 / 类名等说明补丁点所必需的**互操作事实**不属于反编译产物，见下文「IP 与合规」）；
> 使用前请自行购买游戏并遵守其服务条款与最终用户许可协议，**请勿用于传播盗版或破解**。
> 若任何权利人认为本仓库内容不当，请通过 Issue 联系，我们核实后会调整或下线相关内容。
> 完整条款见 [NOTICE.md](NOTICE.md)。

---

## 第 0 条纪律：像游戏本身就有无障碍，不像外挂

> 「你不要把 mod 写得跟外挂似的，要写得像游戏本身就有这个无障碍一样。」

这句话是 0.2.7.0 的总纲，排在「三条铁律」之前，所以叫**第 0 条纪律**。
完整判据、反模式表与证据要求见 [`docs/交互形态纪律.md`](docs/交互形态纪律.md)；
逐作落地用模板 [`docs/templates/交互形态判定.md`](docs/templates/交互形态判定.md)。

**一句话判据：关掉补丁，游戏该怎么玩还怎么玩；打开补丁，只是把游戏本来就能看 / 能操作的东西，用朗读与键盘等价地补出来 —— 玩家不需要先学会一套补丁专属的操作方式。**

具体七条：

1. **入口走游戏自己的输入**：界面操作从游戏本来就接受键盘的入口进去，不先按一个补丁热键「进入导航状态」。
2. **当前项就是游戏的选中项**：复用游戏自己的焦点 / 选中态 / `EventSystem`，不在补丁里另维护一份焦点索引。
3. **按键语义是游戏的语义**：方向键、回车、Esc 的行为应与这个游戏本就支持的键盘玩法一致；补丁不发明「元操作」。
4. **可摘除**：不装 / 关掉补丁时，游戏的键位、焦点、画面、存档行为都不变。
5. **不添可见物**：不画焦点框、不弹提示条、不盖一层补丁自己的 UI；输出就是朗读。
6. **朗读由游戏事件驱动、标签来自游戏文本**：读的是游戏真的显示 / 发生的内容，不是补丁扫屏猜出来的；对象名 / 注册名只进日志，不当朗读标签。
7. **浏览 / 激活分离**：方向键与朗读只负责「看 / 听」；购买、确认、跳转、读档必须来自玩家显式按键，并走游戏自己的 Submit / Click / 动作函数。

**三条路线**（P0 必判，结论写进本作 `docs/交互形态判定.md`）：

| 路线 | 前提 | 补丁做什么 | 不做什么 |
|---|---|---|---|
| **A 复用** | 游戏本身已有完整键盘控制（不装补丁即可纯键盘走完全流程） | 只补朗读、文本清洗、焦点事件朗读 | 不碰输入、不改键位、不接焦点 |
| **B 补全** | 有键盘，但某些界面缺键 / 缺焦点 | 在**游戏自己的输入方法 / 焦点机制**上补键（Harmony 挂游戏自己的输入函数），沿用游戏键位习惯 | 不新增模式开关；补不全的界面如实登记遗留缺陷 |
| **C 制造** | 没有键盘操作，甚至没有控件模型 | 调用游戏自己的动作函数（`onClick` 目标、选项选择函数、面板开关函数），把键盘接到这些函数上 | 不合成鼠标 / 键盘输入，不新建 UI 层，不加模式开关 |

判定顺序永远是 **A → B → C**：能复用就不补，能补在游戏层就不在补丁层新建。
做不到「无模式」时允许退让，但必须 ① 在判定文档写「遗留缺陷」、② CHANGELOG 写明、
③ 测试问卷单列；**不许让玩家以为这是推荐形态**。

**反模式**（出现任一条即不合规）：补丁专属「导航模式」热键 / 自扫屏并维护并行焦点 /
劫持或静音游戏 `submit` 来「接管」界面 / 扫屏猜当前界面 / 自绘覆盖层 / 合成输入 /
让玩家背临时编号 / 全局读键却没有焦点门 / 把导航模式当新作默认。
完整 X1–X9 见纪律文档 §4。

**与红线的关系**：外挂形态往往同时扩大可达范围（扫到隐藏控件、激活不可用项），
但**即使没扩大，形态本身也不合格**。因此新增红线 3（见「三条不许越过的红线」）。

**遗留说明**：本仓库 `platform/UiNav.cs` 的「Tab 进入 / 退出导航模式」是 0.2.x 的遗留实现，
**不是合规范本**。0.2.7.0 起新作生成器默认关闭它（`CfgMenuNav = false`），只保留给老作
逐字节兼容；新作必须先做 A/B/C 判定。

---

## 这个仓库是什么

三个已发布仓库不是三个独立项目，而是**同一套代码的三次「复制—改名—局部改写」**：

| | belfry | noexistence | transparenther |
|---|---|---|---|
| 技术栈 | Mono / BepInEx 5 | IL2CPP / BepInEx 6 | Mono / BepInEx 5 |
| `Sapi.cs` / `Nvda.cs` 差异 | 基准 | 仅 `namespace` | 仅 `namespace` |
| `Speech.cs` 差异 | 基准 | 3 行 | 10 行（**删掉了诊断日志块**） |
| `UiNav.cs` 差异 | 基准 | 269–487 行 | 90–136 行 |
| `Plugin.<成员>` 跨文件引用 | 63 处 | 117 处 | 64 处 |

平台层三作几乎逐字节相同（差异只有 `namespace` 一行），真正逐作改写的只有
**文本清洗规则**和 **Harmony 补丁点**。既然事实上就是同一份，就把它固化成模板。

**复制式复用有一条已经应验的教训**（流水线 §1.3）：

> 平台层会**单向退化** —— 某一作修好的东西不会回流到其余两作，
> 反而会在下一次复制时被更旧的版本覆盖。

TransparentHer 就是这么丢掉 `[朗读]` 诊断日志块和 `UiNav.Diag()` 的。
本仓库存在的意义就是止住它：**接口固化，平台层只抄不改。**

> **本仓库已按公开仓库的标准整理。** 仓库里只有自己写的框架代码、第三方许可证文本、工程文档，
> 以及一处已列明权利人与来源的上游补丁片段（`licenses/il2cppinterop-pr277.patch`，Alec Hall，LGPL-3.0）——
> **不含任何游戏资源、不含任何剧本原文**；也**不含反编译生成的代码文件、类型定义与方法体**
> （仓库里出现的方法名 / 类名是说明补丁点所必需的**互操作事实**，见下面的「IP 与合规」）。
> 使用本仓库制作补丁时需要**自备正版游戏**；提交前的机械守卫见
> `build/check-staged.ps1.template`（逐作骨架里由 `tools/new_game.py` 生成为
> `tools/check-staged.ps1`）与本文件同级的 `.gitignore` 第 1 节。

### 第 4–7 作带来的变化（0.2.5.0）

七个作品之后，「拷贝」这件事本身也暴露了新问题：

- **平台层确实收敛了，但会停在不同版本**：第 6 作（manosaba）的平台与 Framework 0.2.4.0
  只差 1 个文件 5 行；第 5 作（justlilith）用 0.2.x 但踩了 `NameAlias` 大小写重复键；
  第 4 作（aliya）因游戏用 UI Toolkit 而自研导航；第 7 作（MeiKong）停在 0.1.1.0。
  → 新增「逐作升级平台层」8 步（流水线 §6.5）与「按 tag 逐文件哈希」纪律（G33）
- **出现了新的界面技术栈**：UI Toolkit（零 uGUI `Selectable`）让 `UiNav` 整套失效。
  → 平台层不改，L3 另走「虚拟控件桥 / 临时编号菜单 / 只读扫描」三条补法（流水线 §3.1–3.2）
- **出现了新的静默失败**：补丁挂载 ≠ 命中、合成输入 ≠ 真实输入、等待玩家输入时不能响应热键、
  IL2CPP 类型进程外测不到。→ 流水线 §5.4 的 G13–G36 与 I4–I6
- **骨架生成器第一次被真实使用**：漏 `GlobalKeys.cs`、不生成 `Choices.cs`、
  Plugin 模板只有 Mono、build/release 只有 BepInEx 5、不生成根 LICENSE/NOTICE/CHANGELOG。
  → 0.2.5.0 修模板与 `compile_check`（详见 CHANGELOG）
- **诚实边界**：本轮新增的结论来自对四个仓库的只读审计与静态验证；
  除注明「已实机」的条目外，**没有在游戏里跑过**（见「尚未验证的部分」）

### 第 8–10 作带来的变化（0.2.6.0）

第 8–10 作不是 Unity，把「平台层可拷贝」这个前提也打穿了：

- **第 8 作《千恋＊万花》是 KiriKiri Z（32 位原生）**：引擎**不会**加载 `plugins\*.dll`，
  唯一预加载点是游戏自己的启动脚本 → 只能改 `data.xp3`；导航没有控件模型，只有 40px 格点；
  输入走 DirectInput，`PostMessage` 无效。→ 流水线 §3.3 第四条路线 + §5.5 的 G37–G45
- **第 9 作《永恒与星辰与日常》是 Ren'Py**：脚本运行时本身就是 API，补丁是松散 `.rpy` 叠加层；
  但钩子「存在」不等于「被调用」，`init` 顺序错一拍就静默失效、引擎 lint 仍 exit 0。
  → 流水线 §3.4 第五条路线 + §5.6 的 G46–G55
- **第 10 作（NVDA 双进程）是反例**：换宿主不是第四种 L3 补法，L1 完全不可复用，
  还违反「逐作朗读只经 Repeat」的纪律。→ 流水线 §3.5 明确否决，只吸收 §5.7 的测试方法论
- **框架边界因此写死**：**L1 只服务 Unity（Mono / IL2CPP）；契约、纪律、工具链跨引擎。**
  生成器必须 `--route unity|krkrz|renpy`，非 Unity 不硬套 P0–P8 的平台层步骤
- **诚实边界**：第 8 作只到「代码 + 自检，未实机」；第 10 作没有日志/测试/构建产物。
  引用时带强度，不要和 manosaba 同级看待

### 外部评审带来的变化（0.2.7.0）：第 0 条纪律

一位有实战经验的评审点破了此前没被当成问题的问题：

> 「你不要把 mod 写得跟外挂似的，要写得像游戏本身就有这个无障碍一样。」

于是把「交互形态」升格成第 0 条纪律，并据此回查了现有实现：

- **`UiNav` 的导航模式是典型的外挂形态**：Tab 进入 / 退出、每帧扫 `Selectable`、
  在模式里接管 `submit`、给未命名控件念「第 N 项」、无控件时让玩家背临时编号。
  这些不是「无障碍」，而是**在游戏旁边又搭了一套操作层**；它同时带来扩大可达范围的风险。
  → 列为遗留实现，新作默认关闭，只给老作逐字节兼容（见 `docs/交互形态纪律.md` §2、§7）
- **纪律的落点是模板与默认值，不是文档里的一句话**：`CfgMenuNav` 默认改为 `false`；
  安装说明不再写「Tab 进入导航模式」；测试问卷第 2 节改为第 0 条纪律的七问验收；
  生成器多产出一份 `docs/交互形态判定.md`，未判定不得进 P2。→ CHANGELOG 0.2.7.0
- **判定顺序 A → B → C**：优先复用游戏自己的完全键盘控制（A），不够则在游戏自己的
  输入 / 焦点层补全（B），再没有才调用游戏自身动作函数制造（C）；三条都不许新增
  补丁专属模式开关。→ 流水线 §0.5、§3.6、§5.8（G61–G66）、P3 / P4 / P8
- **诚实边界**：A/B/C 判定**尚未对任何新作实机执行**；生成器的默认值改动只做了结构冒烟，
  未在真实新作上跑界面操作。老作行为不变，因为旧字段与旧代码全部保留

---

## 三层架构

```
┌──────────────────────────────────────────────────────────┐
│ L1 平台层（逐字节复用，永不逐作改写）                      │
│   platform/Speech.cs  后端链 Tolk→NVDA→争渡→SAPI + 定期重试 │
│   platform/Nvda.cs    nvdaControllerClient.dll 探测与朗读 │
│   platform/Zdsr.cs    争渡读屏 ZDSRAPI（运行时按目录加载） │
│   platform/Sapi.cs    纯 P/Invoke + vtable 的 ISpVoice    │
│   platform/UiNav.cs   Selectable 导航引擎（0.2.x 遗留）    │
│   platform/KeyEdge.cs 带「松开闩锁」的单次按键检测（见下） │
│   platform/Hotkey.cs  "F9"/"Alt+Shift+F9" 按键描述解析    │
│   platform/GlobalKeys.cs Win32 全局按键（窗口没焦点时兜底）│
│   platform/Repeat.cs  重读缓冲区 —— **唯一出口，逐作绕不过** │
├──────────────────────────────────────────────────────────┤
│ L2 契约层（每作一个薄适配文件，固化 ABI）                  │
│   contract/A11yHost.cs  共享层唯一可见的宿主              │
│   Plugin.cs（逐作）     BepInEx 入口：注册配置、注册补丁   │
├──────────────────────────────────────────────────────────┤
│ L3 逐作层（真正的开发工作量所在）                          │
│   TextProc.cs     原始文本 → 可朗读文本（本作专属规则）    │
│   Patches/*.cs    Harmony 补丁点（按反编译实查的方法名）   │
│   Choices/Qte/…   本作特有的交互形态                      │
└──────────────────────────────────────────────────────────┘
```

### L1 与逐作之间的接口就是 `A11yHost`

| 平台层原来写的 | 现在写的 | 语义 |
|---|---|---|
| `Plugin.Log` | `A11yHost.Log` | 共享层唯一日志出口 |
| `Plugin.CfgSpeechBackend` | `A11yHost.CfgSpeechBackend` | 语音后端（自动 / Tolk / NVDA / SAPI） |
| `Plugin.CfgDiagLog` | `A11yHost.CfgDiagLog` | 朗读诊断日志 |
| `Plugin.CfgVisibleOnly` | `A11yHost.CfgVisibleOnly` | 导航只含可见控件 |
| `Plugin.CfgSortByPosition` | `A11yHost.CfgSortByPosition` | 按屏幕位置排序 |
| `Plugin.CfgExcludeNames` | `A11yHost.CfgExcludeNames` | 人工排除名单（祖先链匹配） |
| `Plugin.CfgQuitConfirm` | `A11yHost.CfgQuitConfirm` | 危险操作二次确认 |
| `Plugin.CfgQuitNames` | `A11yHost.CfgQuitNames` | 需确认的控件名 |

> 其中 `CfgVisibleOnly` / `CfgSortByPosition` / `CfgExcludeNames` / `CfgQuitConfirm` /
> `CfgQuitNames` 从 0.2.7.0 起在契约层注释里标为「遗留·仅 UiNav 使用」；保留它们是为了
> 老作的配置项与行为逐字节不变，**不等于推荐新作继续使用**。

### 逐作层必做：绑一个「切换语音后端按键」

`Speech.CycleAvailable()` 是 L1 能力（0.2.0.0 起），但**按键必须在逐作层注册** ——
平台层不知道逐作的配置项，也不会自己读键。所以每个作品的 `Plugin.cs` 都要：

1. 注册配置 `"切换语音后端按键"`，默认 `Alt+Shift+F9`（避开游戏自己的键，以及各作己用的 F9）；
2. 在 `Update` / `TickOnce` 里用 `Hotkey.Down(spec)` 判边沿（支持 `Alt+Shift+F9` 这类写法）；
3. 把 `Speech.CycleAvailable()` 的**返回值经 `Repeat.Say` 念出来** —— 不要用 `Speech.Speak`：
   逐作层直接走 Speech 会绕过重读缓冲区，`tools/lint_repeat.ps1` 会拦。

为什么这是「规则」而不是「可选」：读屏可能中途退出、后启动或探测失败（NVDA 重启、
Tolk 探测不到、SAPI 声卡切换）。没有这个键，玩家在游戏里**没有任何自救手段**，
只能退出游戏重进 —— 而 `Ready()` 的 10s 重试只覆盖「启动时不可用」这一种情况。

平台层**代码里**已经一处 `Plugin.` 引用都不剩（注释里保留旧写法作说明；`tools/compile_check.ps1` 会剥掉注释后断言这件事）。

---

## 目录结构

```
A11yFramework/
├─ docs/
│  ├─ 无障碍补丁流水线.md          ★ 设计依据与全部证据索引
│  ├─ 交互形态纪律.md             ★ 第 0 条纪律：像游戏本身就有无障碍（0.2.7.0）
│  ├─ 实践仓库经验-第4至7作.md     ★ 第 4–7 作逐作经验（UI Toolkit / 平台漂移 / 工具链）
│  ├─ 实践仓库经验-第8至10作.md    ★ 第 8–10 作逐作经验（KiriKiri Z / Ren'Py / NVDA 反例）
│  ├─ 协作指南-与AI协作的人类.md   ★ 协作规范：人类（与 AI 协作）岗位说明书
│  ├─ 协作指南-独立人类开发者.md   ★ 协作规范：无 AI 单人执行速查
│  ├─ 协作指南-AI开发者.md         ★ 协作规范：AI 协作者操作纪律
│  ├─ 发布治理公约.md              ★ 版本 / tag / 三件套 / 禁手打包四条
│  └─ templates/                   逐作文档骨架
│     ├─ 无障碍可行性验证.md       P0 的产物（一份文档，不是一个插件）
│     ├─ 交互形态判定.md           P0 必填：A/B/C 判定 + 逐界面键盘清点 + 遗留缺陷
│     ├─ project_status.md         逐作单入口：模块索引 / 证据等级 / 待实机 / 遗留（0.2.7.1）
│     ├─ 测试问卷.md               P4 的载体（十节，第 2 节第 0 条纪律、第 8 节是硬要求）
│     ├─ 安装说明.md               发布包内文档（逐作重写）
│     └─ 常见问题.md               发布包内文档（跨作可复用）
│
├─ platform/                       L1 平台层（冻结层，逐作不改）
│  └─ Repeat.cs                    重读缓冲区：逐作层只能往里塞
│  ├─ Speech.cs
│  ├─ Nvda.cs
│  ├─ Sapi.cs
│  ├─ KeyEdge.cs                   ← 组装时从 belfry 提升上来，见 CHANGELOG
│  └─ UiNav.cs                     ← 已改成 internal static partial class（0.2.x 遗留）
│
├─ contract/
│  └─ A11yHost.cs                  L2 契约层（每作一份，只填值不写逻辑）
│
├─ templates/
│  ├─ game/
│  │  ├─ Plugin.cs.template        BepInEx 入口 + 配置分组 + 补丁点 / 交互形态骨架
│  │  ├─ TextProc.cs.template      文本清洗（每作必须重写）
│  │  ├─ Choices.cs.template       选项层空壳（Plugin 的 TickUiNav 会调用）
│  │  ├─ UiNav.Game.cs.template    UiNav 的逐作区（遗留；别名表 + 姓名框探测）
│  │  └─ GameA11y.csproj.template  按 §3 路线选 Mono 或 IL2CPP 段
│  └─ probe/
│     ├─ ProbePlugin.cs.template   最小探针插件（转储运行时事实）
│     └─ Probe.csproj.template
│
├─ build/
│  ├─ build.ps1.template           下依赖 → 编译 → 组包（含 3 条发布前守卫）
│  ├─ release.ps1.template         打发布 zip
│  ├─ makezip.ps1.template         ★ 绝不要用 Compress-Archive，见下
│  └─ check-staged.ps1.template    提交前守卫（拦截不该入库的东西）
│
├─ probe/
│  ├─ run_probe.ps1.template       编译 + 部署 + 启动 + 收日志
│  └─ screenshot.ps1.template      截图取证
│
├─ licenses/                       三仓许可证并集（LGPL 要求随二进制附文本）
│  ├─ THIRD-PARTY-NOTICES.example-{belfry,transparenther}-mono.txt
│  ├─ THIRD-PARTY-NOTICES.example-noexistence-il2cpp.txt
│  └─ il2cppinterop-pr277.patch    IL2CPP 路线需要的上游补丁
│
└─ tools/
   ├─ new_game.py                  从本仓库生成一个新作的骨架
   ├─ l1-files.txt                 ★ L1 清单唯一真源（生成器/自检/文档共用）
   ├─ compile_check.ps1            ★ 双模式：Framework 编译自检 / 逐作仓静态守卫
   ├─ lint_repeat.ps1              重读缓冲区唯一出口的静态断言
   ├─ zdsr_selftest/               ★ 争渡后端 + 按键解析的机械自检（桩 DLL，不需要真读屏）
   └─ assemble_from_sources.py     从三个源仓库重新组装 platform/ 与 licenses/
```

---

## 怎么用它开一个新作

### 0. 开始前：先查公开资料，再找测试通道

这两件事的顺序不同：公开资料在 P0 之前查，测试通道在请玩家测试之前定（流水线 §3.7）。

- **公开资料**：先检索攻略、截图、界面、玩法与操作方法，建立「本作有哪些界面、玩家怎么走」
  的清单，减少盲目逆向。资料只作线索：版本 / 语言 / 平台可能不同，攻略还可能剧透或过时；
  每条结论回到当前版本实机核实（证据分级见流水线 §7），不许把攻略里的方法名、键位当依据。
- **测试通道**：先找游戏自带的开发者面板 / 调试工具 / 控制台；没有的话，再按逆向难度与
  流程长度决定是否加「快速跳转测试单元」。测试单元只进测试构建、发布包默认关闭、
  不注册玩家热键、不绕过限时 / 剧透 / 可达范围，**不算无障碍功能**。
- 落盘：作品根的 `无障碍可行性验证.md` §0.1 / §0.2 与 `docs/project_status.md` §1。

### 1. 判定技术栈路线（第 0 个决策，决定后续一切）

看游戏目录里是哪一个：

| | **Mono 路线** | **IL2CPP 路线** |
|---|---|---|
| 判定 | `<Game>_Data\Managed\Assembly-CSharp.dll` | `<Game>_Data\il2cpp_data` + `GameAssembly.dll` |
| 参考实现 | transparenther（v0.5.9.0）、belfry | noexistence |
| BepInEx | **5.4.23.5** | **6.0.0-be.788** |
| 插件入口 | `BaseUnityPlugin` | `BasePlugin` |
| TFM | `netstandard2.1` | `net6.0` |
| 引用来源 | `<游戏目录>\<Game>_Data\Managed\*.dll` | `<游戏目录>\BepInEx\interop\*.dll` |
| 前置条件 | 无 | **必须先装 BepInEx 6 并跑一次游戏**生成 `interop\` |
| 额外配置 | — | `AllowUnsafeBlocks` + `<CodePage>65001</CodePage>` |

**如果两个都不是 Unity**（第 8–10 作之后新增的两条路线，流水线 §3.3–§3.5）：

| | **KiriKiri Z 路线** | **Ren'Py 路线** |
|---|---|---|
| 判定 | 版本资源 `ProductName=TVP(KIRIKIRI) Z core`、PE32、无 `Managed` | 目录有 `renpy\`、`game\*.rpy`/`.rpa` |
| 补丁形态 | 原生 C++ `V2Link` 插件 + 注入启动脚本（改 `data.xp3`） | 松散 `.rpy` 叠加层（不碰 `.rpa`） |
| 平台层 | **完全不可复用**（C++/32 位/DirectInput） | **完全不可复用**（Python 脚本） |
| 生成器 | `--route krkrz`：**识别后拒绝**（exit 2 + 手工清单），不生成半成品 | `--route renpy`：**识别后拒绝**（exit 2 + 手工清单） |
| 必读 | 流水线 §3.3、§5.5（G37–G45） | 流水线 §3.4、§5.6（G46–G55） |

> **边界**：这两条路线只继承 `A11yHost` 的**语义**（配置、唯一朗读出口、导航开关、诊断）
> 与本仓库的纪律，不继承 `platform/`。宿主层各写各的，别为了「统一」把 L1 弄脏。
> NVDA 双进程路线已明确否决（§3.5），只保留其测试方法论（§5.7）。

### 2. 判定交互形态（第 0 个决策之二）

在写任何界面相关代码之前，先回答「本作有没有完全键盘控制」。结论写进
`docs/交互形态判定.md`（生成器会拷一份空模板），**P0 没写结论不进 P2**。

三条路线（判据见第 0 条纪律）：

- **A 复用** —— 不装补丁就能纯键盘走完全流程（逐界面清点：标题 / 存读档 / 设置 / 画廊 /
  选项 / 确认框 / 本作特有）。证据是**不装补丁的纯键盘全流程记录**。
  补丁只补朗读，不碰输入与焦点。
- **B 补全** —— 有键盘但某些界面缺键 / 缺焦点。补在游戏自己的输入方法或焦点机制上
  （Harmony 挂游戏函数的输入入口），沿用游戏键位习惯，**不新增模式开关**。
- **C 制造** —— 没有键盘操作甚至没有控件模型。调用游戏自己的动作函数（`onClick` 目标、
  选项选择函数、面板开关函数），把键接到这些函数；不合成输入、不新建 UI 层。
  做不到「无模式」时写进遗留缺陷，不许默认化。

> **不再把 `UiNav` 当默认答案。** 它是 0.2.x 遗留的「Tab 导航模式」，只给老作兼容；
> 新作只有在判定为 C、且明确登记为遗留缺陷时才临时启用（`CfgMenuNav = true`），
> 并在安装说明 / 测试问卷里单列为遗留形态。

### 3. 生成骨架

```
python tools/new_game.py --ns MyGameA11y --game MyGame --exe MyGame.exe ^
    --guid mygame.a11y.reader --title 《我的游戏》 --route mono --out .\MyGameA11y
```

它做这些事：拷 `platform/` + `contract/`、替换 `namespace`、套用 `templates/`
（去掉 `.template` 后缀、替换占位符）、建好 `mod/` + `probe/` + `tools/` 目录。
**生成之后平台层就不要再改了** —— 改了就不再是冻结层。

0.2.5.0 起生成器还会：按 `tools/l1-files.txt` 清单拷贝 L1（Framework 里的唯一真源，
生成器不另写第二份名单，且校验 `platform/` 与清单双向一致）、生成 `Choices.cs` 空壳与
根 `LICENSE` / `NOTICE.md` / `CHANGELOG.md`、支持往已有目录 `--merge` 补文件而不嵌套
`mod\mod`，并做**结构冒烟**：必备文件齐全、csproj 能当 XML 解析（防 MSB4025）、
`NameAlias` 按忽略大小写查重。真正的 `dotnet build` 冒烟仍需在有游戏目录的机器上跑
（生成器只做静态部分）。

0.2.6.0 起生成器还**按路线把关**：`--route` 支持 `mono|il2cpp|krkrz|renpy`，
但后两者以及 `--gamedir` 探测到非 Unity 的情况会 **exit 2、不写任何文件**，
打印流水线 §3.3/§3.4 的手工最小清单；确认是误判时用 `--force-route` 跳过探测。
**它不会自动生成 C++/Ren'Py 骨架** —— 没有实机验证的模板只会骗人。

0.2.7.0 起生成器按第 0 条纪律把关：额外拷 `docs/交互形态判定.md`（空模板）；
生成的 README / 安装说明**不再出现「Tab 进入导航模式」这类补丁专属模式键**；
骨架里 `CfgMenuNav` 默认 `false`，`TickUiNav` 处留的是「按 A/B/C 在本作实现」的注释；
结构冒烟会断言判定文档存在、README 无补丁专属模式键、`CfgMenuNav` 默认关闭，
漏了直接 exit 1。**它不会替你做判定** —— A/B/C 必须对每个界面实机确认。

0.2.7.1 起生成器还多拷一份 `docs/project_status.md`（项目状态单入口：模块索引 /
证据等级 / 待实机验证 / 遗留缺陷），结构冒烟断言它含「模块索引 / 待实机验证」。
交接不再只靠聊天记录；证据分级与 STOP 写进流水线 §5.9 / §7，出口清单 §8 同步。

### 4. 填契约层

`Plugin.Awake` 里按顺序填空（`contract/A11yHost.cs` 的注释里有一份可抄的清单），
最后调一次 `A11yHost.Validate()` —— 漏填会写一行 Warning，而不是静默失效。

### 5. 逐作层（真正的工作量）

按依赖与风险递增的顺序做（流水线 §6 P3）：

1. **`TextProc.cs`** —— 先用 P0 导出的剧本表**离线**跑清洗规则，不进游戏就能验证
2. **台词朗读** —— 只挂「抓住当前台词」一个点，先把最短闭环跑通
3. **选项 + 编号选择 + 重读**
4. **限时选择** —— 只改 `ref delay`
5. **交互形态实现（第 0 条纪律）** —— 按本作 `docs/交互形态判定.md` 的 A/B/C 判定走：
   A 类只补朗读；B/C 类把键盘接在游戏自己的输入 / 焦点 / 动作函数上，
   **不新增导航模式开关**。`UiNav` 是遗留、默认关闭，只有判定为 C 且登记遗留缺陷时才临时启用；
   UI Toolkit 等无 `Selectable` 的界面仍按流水线 §3.1–3.2 的 L3 补法，但以第 0 条纪律为前提；
   全程**先别动平台层**
6. **本作特有形态** —— QTE / 手机 / 手书 / 特殊演出（**每作都会冒出一个**）
7. **现实时间等待 / 限时选择** —— 只改截止时刻或 `ref delay`，绝不写存档字段
8. **感知缺口** —— 浮字/字幕用只读扫描；图像消息如实声明读不了

> ### 第 0 条纪律与三条铁律（三作反复验证过的）
>
> **0. 交互形态先过第 0 条纪律** —— 先判 A/B/C 再写界面代码；不许把导航模式当默认，
> 不许新增补丁专属模式键。判据见 [`docs/交互形态纪律.md`](docs/交互形态纪律.md)。
>
> 1. **不许猜方法名和对象名** —— 只能来自反编译实查（`ilspycmd`）或探针场景树转储。
> 2. **不许把「没实测」说成「已验证」** —— 未复测就写 **尚未实机复测**。
> 3. **别名表每一条都要有依据** —— 在注释里写明来自哪个方法 / 哪次探针。

---

## 平台层里已经固化的东西（照抄，不要重新发明）

### `Sapi.cs` —— Windows 内置语音，纯 P/Invoke

> **绝不要用** `Type.GetTypeFromProgID("SAPI.SpVoice")` + `InvokeMember`。
> Unity 的 Mono **没有实现** COM 后期绑定，实机日志是
> `SAPI 不可用: NotImplementedException`，表现是整局游戏一片安静。

已实机验证的 vtable 槽位（**错一位就会当场露馅**）：

```
0  QueryInterface        1  AddRef              2  Release
3  SetNotifySink         4  SetNotifyWindowMessage
7  SetNotifyWin32Event   10 SetInterest         11 GetEvents
16 Pause                 17 Resume              18 SetVoice
20 Speak                 21 SpeakStream         22 GetStatus
28 SetRate               29 GetRate             30 SetVolume
31 GetVolume             32 WaitUntilDone       33 SetSyncSpeakTimeout
```

- `CLSID_SpVoice = 96749377-3391-11d2-9ee3-00c04f797396`
- `IID_ISpVoice  = 6c44df74-72b9-4992-a1ec-ef996e0422d4`
- `COINIT_APARTMENTTHREADED = 0x2`，`CLSCTX_ALL = 0x17`
- **`SPF_ASYNC = 1` 必须置位**：SAPI 默认同步朗读，会阻塞 Unity 主线程导致游戏卡死
- `Stop()` = `Speak(NULL, SPF_ASYNC | SPF_PURGEBEFORESPEAK)`（`SPF_PURGEBEFORESPEAK = 2`）
- 初始化时**先读 rate/volume 验证 vtable 槽位** —— 错了在这一行露馅，
  而不是等玩家需要朗读时静默失败

### `Speech.cs` —— 后端链

- 自带 NVDA / 争渡 / SAPI 三级，**不强依赖 Tolk**（维护分支 `ndarilek/tolk` 有 CI 构建的 `tolk.zip`，但只有 `master`
  分支、没有版本 tag；Tolk 是 **LGPL-3.0**，随包分发须附许可全文与来源）
- 后端选择可被配置钉死（排查用）；**钉死后不可用不会回退**，这是刻意的
- 初始化失败时把每个后端的结论串成一行日志（`Verdict()`），一眼看出「为什么全灭」
- 朗读抛异常 → 后端降级为 `None` 并允许重试，**绝不把异常抛给游戏主循环**
- `CycleAvailable()`：运行中切到下一个**当前可用**的后端，写回配置文件并返回播报文本
  （由逐作层念出来 —— 平台层自己发声会绕过重读缓冲区）。「自动」这一档有三条被实测逼出来的规则，
  见 CHANGELOG 0.2.0.0

### `Zdsr.cs` —— 争渡读屏（ZDSR）

- 运行时按**这个顺序**找 `ZDSRAPI[_x64].dll`：
  **注册表登记的安装目录 → 默认安装目录 → 插件目录（若你自己在发布包里放了兜底副本）→ 游戏目录**。
  注册表那条是实查出来的（`争渡读屏 → InstallLocation`），所以装在非默认位置的玩家
  不需要做任何事；官方建议优先用安装目录那份（跟着读屏一起升级）
- **某一份报版本不匹配（`InitTTS=1`）时自动换下一份候选** —— 随包那份过期不会卡死玩家，
  安装目录那份坏掉时也还有兜底
- **可用性判据只能是 `GetSpeakState() ∈ {3,4}`**：未授权时 `Speak()` 照样返回 0，
  拿返回值当判据就是「日志一片绿、耳朵一片安静」
- 读屏没运行/未授权 → 如实判不可用，让链子继续走 SAPI；掉线 5 秒后可恢复
- `A11Y_ZDSR_DIR` 环境变量可把搜索范围钉在若干目录（用 `;` 分隔；自检也靠它）
- 注册表用 advapi32 P/Invoke 直接读，不用 `Microsoft.Win32.Registry` —— 后者会把
  NuGet 依赖带进平台层，而这一层必须对 Mono 与 IL2CPP 都零依赖
- 点显器（`Braille` 导出）接口已封装但**尚未接入朗读通路** —— 本机没有点显器，接上去无法验证
- **随包兜底那份 dll**（指你自己制作发布包时可选放入的那份；本仓库不随附）与致谢说明见 CHANGELOG 0.2.1.0

### `Hotkey.cs` —— 按键描述解析

- 支持 `F9` / `Alt+Shift+F9` / `Ctrl+Alt+F9` / 留空停用；左右两侧的修饰键按同一个处理
- 0.2.3 起支持 `Ctrl+Alt+Plus`（也认中文「加号」）：主键映射到 `KeyCode.Equals`
  并**强制要求 Shift 按住**（主键盘 `+` 本来就是 Shift+Equals）。小键盘加号
  （`KeypadPlus`）是另一个键，**不会**触发；纯 `Ctrl+Alt`（没有主键）也不会触发。
  用途：《不/存在的莉莉丝》把导航开关定成「Ctrl+Alt+主键盘加号」，避开游戏自带的
  9 条 `Ctrl+Alt+字母` 热键
- 0.2.5 起 `"Ctrl+Alt+="`（也认全角「＝」）可直接写：主键映射到 `KeyCode.Equals`。
  之前 `Enum.TryParse("=")` 会**静默失败**，表现为热键完全没反应（G32）。
  《魔法少女ノ魔女裁判》的「重读」键就从这个坑里改过来
- 全局按键（0.2.3）：`Hotkey` 通过 `GlobalHeld` / `GlobalPressed` 两个委托接收
  `GlobalKeys`，自己不引用它 —— 否则本文件就没法被 `tools/zdsr_selftest` 单文件编译
- 拒绝纯数字（`Enum.TryParse("0")` 会成功但得到 `KeyCode.None`，流水线 G3）
- 配置写错时返回人话原因，由调用方决定怎么记日志 —— 本文件不写日志、不引用 A11yHost，
  所以能被独立自检程序直接编译

### `GlobalKeys.cs` —— 窗口拿不到焦点时的按键兜底（0.2.3）

**问题（实机取证）**：《不/存在的莉莉丝》的 Unity 窗口 `class = UnityWndClass`、
`exstyle = 0x080800B0`（`WS_EX_NOACTIVATE | LAYERED | TOOLWINDOW | TOPMOST | TRANSPARENT`）。
默认「单击穿透」模式下它**永远拿不到键盘焦点** —— `SetForegroundWindow` /
`AttachThreadInput` / `SwitchToThisWindow` 都试过，前台始终是 Program Manager 或浏览器。
于是 `UnityEngine.Input` 读不到任何键，UiNav 的导航开关、方向键、回车、数字键
**全部静默失效**。这不是绑定问题，是焦点依赖。

**做法**：Win32 `GetAsyncKeyState` **轮询**全局按键状态。

- 不装全局钩子（`SetWindowsHookEx`）、不做 DLL 注入、不碰游戏线程
- 不依赖窗口焦点：前台是任何程序都能读到（这正是需求）
- `GetAsyncKeyState` 只回答「现在是否按住」，没有按下沿 —— 边沿由
  `GlobalKeys.Pressed` / `KeyEdge.Pressed` 的静态表自己算（`held && !prev`）
- 非 Windows / 拿不到 `user32.dll` 时 `Available` 一次探测后固定 `false`，
  **永不重试**，调用方自动退回纯 `Input`，不抛异常也不刷日志
- 只引 `UnityEngine`（`KeyCode`）与 `System.Runtime.InteropServices`；
  KeyCode→VK 表覆盖 Tab / Return / 方向键 / 翻页 / 首尾 / 字母数字 / 小键盘 /
  常用符号（含 `Equals` `Minus` `KeypadPlus`）/ 左右修饰键 / F1–F12

**怎么开**（逐作显式，默认关）：

```csharp
A11yHost.UseGlobalKeys = true;   // Plugin.Awake；窗口拿不到焦点的作才需要
```

打开后 `KeyEdge` 与 `Hotkey` 的 held/down 都取「`Input` 或全局」并集；
其余行为与 0.2.2 逐字节一致。开关的接线方向是 platform → contract：
`A11yHost` 只放一个 bool，平台层每帧懒同步它（`GlobalKeys.Reading`），
契约层不反向引用平台层。

> **安全边界**：`GetAsyncKeyState` 读的是**整机**按键状态，与前台是谁无关。
> 打开后玩家在别的程序里按导航键也会触发 —— 这是「全程焦点可用」的实现代价，
> 所以必须逐作显式打开，不能做成平台默认。

0.2.5 起契约层多一个可选的焦点门：

```csharp
A11yHost.KeyInputAllowed = () => IsGameForeground() && !IsTextInputFocused();
```

留空 = 不设门（前三作行为逐字节不变）；回调抛异常时**失败开放**（按允许处理），
避免一个门把整局热键弄死。`GlobalKeys.Reading` 在门关时会清空边沿表，
防止重新放行时补触发一次「幽灵按键」。**该钩子尚未实机验证**，见 CHANGELOG 0.2.5.0。

### `UiNav.cs` —— 通用导航引擎（0.2.x 遗留形态）

> **遗留警告（0.2.7.0 起）**：本引擎的「Tab 进入 / 退出导航模式 + 每帧扫描 `Selectable`
> + 在模式里接管 `submit`」**不符合第 0 条纪律**，只是 0.2.x 的历史实现。新作默认不启用
> （生成骨架里 `CfgMenuNav = false`），先按 [`docs/交互形态纪律.md`](docs/交互形态纪律.md)
> 做 A/B/C 判定；老作保留本文件是为了行为逐字节不变，**不是给新作抄的模板**。
> 下面这些机制说明只用于维护老作与迁移。

引擎**几乎不引用任何游戏类型**，只认 UnityEngine / TMPro。机制（照抄）：

| 机制 | 实现 |
|---|---|
| 控件发现 | 每帧扫描 `Selectable`（**不依赖游戏提供任何列表**） |
| 分组 | 按控件在 Canvas 下的**顶层祖先**分组；组间按 `CanvasOrder → SiblingIndex` |
| 组内排序 | 字典序：**Row（屏幕上下）→ Left（屏幕左右）→ Path（渲染层级）** |
| 重扫 | **只扫「下一帧」**，且加**场景稳定门禁**（`SceneSettleSeconds = 1.5f`） |
| 位置换算 | `WorldToScreenPoint` 之后再分档（世界坐标 ≠ 屏幕像素） |
| 可见性 | `VisiblyClickable` + `CanvasGroup.alpha` |
| 退出确认 | `QuitConfirmArmed` / `QuitConfirmSeconds = 8f` |
| 输入角色 | `InputFieldRoleName` / `SliderValueText` / `PlaceholderText` |

> **绝不要对 `List.Sort` 的比较函数用「近似相等」当分支**
> （如 `Mathf.Abs(a.Left-b.Left) > 0.01f`）。它不满足传递性，
> 内省排序的结果是**任意的**，而且**不报错**。必须严格字典序。

> **边界**：`UiNav` 只认**可见的 uGUI `Selectable`**。用 UI Toolkit 或自绘界面的作品
> 在这条路上会「导航空转」—— 不要改平台层，按流水线 §3.1–3.2 在 L3 解决
> （虚拟控件桥 / 临时编号菜单 / 只读扫描），并如实说明哪些界面读不到。

---

## 逐作必须重新查的两件事

### 1. 文本清洗（`TextProc.cs`）

各作要处理的类别完全不同：

| 类别 | 《钟塔》 | 《不/存在的你，和我》 | 《透明的她与真实的我》 |
|---|---|---|---|
| 说话人包装 | `【 角色A 】` → 剥掉 | — | — |
| 遮蔽名 | `【 ?  ? 】` → 念「？？？」 | — | — |
| 多人同框 | `【 角色B/角色A 】` → 斜杠念成顿号 | — | — |
| 富文本 ruby | — | `<ruby="注">正文</ruby>`（**正文与旁注都要读**，本作题眼） | — |
| 抹除符号 | — | `█ ■ □` → 念「方块」 | — |
| 行内注释 | — | `;; @wait 2` 之后不朗读 | — |

> **ruby 那条是硬要求**：《不/存在的你，和我》的设计是「正文=表象、旁注=真相」，
> **只读正文会让盲人玩家错过题眼**。这不是优化，是无障碍完整性问题。

### 2. 补丁点（Harmony 挂载）

三作的「功能 → 挂载点」对应关系 —— **功能相同，方法名各不相同**：

| 功能 | belfry | noexistence | transparenther |
|---|---|---|---|
| 抓住当前台词 | `DialogueCommandExecutor.ExecuteDialogue` | `Naninovel.UI.RevealableText.set_Text` | `DialogueSceneManager.StartTyping(string)` |
| 选项出现 | `ChoiceHandler.ExecuteSelectionLogic` | `GenerateSelectionButton` | `DialogueSceneManager.ExecuteSelectionLogic` |
| 限时选择延长 | `ChoiceHandler.AutoDestroyAfterTime`（**只改 `ref delay`**） | （同） | `AutoDestroyAfterTime(ref float, DialogueScene)` |
| 手机消息 | `PhoneDialogueManager.AddMessage` | — | `PhoneDialogueManager.AddMessage(string,bool,PhoneDialogue)` |
| 拦截「推进剧情」 | `GameFlowManager.HandleAdvanceInput` | — | `DialogueButtonClicked` |
| uGUI submit 通路 | `StandaloneInputModule.SendSubmitEventToSelectedObject` | — | 常驻关 `sendNavigationEvents` |
| （本作特有） | — | QTE：`QTEUI` / `QTEScoreComponent` | 倒计时进度条 `FadingSlider.FadeSliderOverTime` |

**挂载点的唯一权威来源**：反编译实查（`ilspycmd`）+ 探针场景树转储。

### 组装时发现的两处（流水线 §1.2 的分类没覆盖到）

把平台层单独拉出来编译（`tools/compile_check.ps1`）之后，暴露出两个
「按文件清单分类、而不是按依赖分类」会漏掉的问题：

**1. `KeyEdge.cs` 其实属于 L1，不是 belfry 专有。**
流水线 §1.2 把它记成「belfry 的按键边沿检测」，暗示是逐作文件；
但平台层的 `UiNav.cs` 引用它 **14 处** —— 不带上它，引擎根本编不过。
本仓库把它提升为冻结层第 5 个文件。它只依赖 UnityEngine，没有任何游戏类型。

> 副产物：另外两作的 `UiNav` 是在 `Update` 里直接写
> `Input.GetKeyDown(...)` 的，没有 KeyEdge 这一层。
> 因为本仓库统一采用 belfry 的 UiNav，所以逐作**必须**一起带上 `KeyEdge.cs`。

**2. `UiNav` 的很多成员是「引擎用、逐作算」的，不能按块切。**
拆 partial 时按注释区块把「姓名输入框」整段搬进逐作区，结果引擎的 `Scan()`
每次重扫都要调 `_inputRoles.Clear()` —— 声明搬走了，引擎就编不过（CS0103）。
最终定下的切法是：

- **声明留在引擎**（`_inputRoles`），因为引擎会直接用它
- **只有「怎么算出这个值」留在逐作区**（`InputFieldRoleName`，里面写死了游戏类型名）

> 教训：拆分平台层的依据是**依赖方向**，不是注释里的区块标题。
> 这也是为什么一定要有 `compile_check.ps1` —— 这种错靠读代码很难发现。

### 一条必须逐作判定的「正确答案」

`EventSystem.sendNavigationEvents` 的处理**必须每作单独判定**，
判据是「游戏自己有没有用 `SetSelectedGameObject` / 选中态」：

- **belfry 不能常驻关** —— 游戏自己就在用 EventSystem 选中态（横条导航、面板提交、
  焦点修正、存档槽 `ISubmitHandler`）。只在导航模式确实要接管那一下按键时才掐。
- **transparenther 应常驻关** —— 游戏全代码无 `SetSelectedGameObject`；
  不关的话，鼠标点过的按钮会在按空格推进剧情时**被重复点击**。

> 两作给出了两个**相反的**正确答案。这正是「平台层不能无脑复制到引擎行为」的例子。

---

## 陷阱清单（可直接当 review checklist）

### 通用

| # | 陷阱 | 正确做法 |
|---|---|---|
| G1 | **对迭代器方法用 Prefix 返回 false 跳过** → 它返回 `null`，调用方是 `StartCoroutine(...)` | 迭代器方法只能改 `ref` 参数 |
| G2 | **Harmony 前缀的参数名必须和运行时一致，不是和反编译结果一致** | 写错名字 → `PatchAll` 抛异常，**其他补丁仍生效**，症状极隐蔽 |
| G3 | **`Enum.TryParse("0")` 成功但得到 `KeyCode.None`**（数值 0），不是 `Alpha0` | 按键配置项先自己映射单个数字 |
| G4 | **别用 PowerShell 文本 cmdlet 改源码**（PS 5.1 按 ANSI/GBK 读无 BOM 的 UTF-8，中文变乱码） | 用 `[System.IO.File]::WriteAllText(..., UTF8Encoding($true))` |
| G5 | **`.ps1` 含中文且无 BOM → PS 5.1 按 GBK 解码 → 语法错误** | 构建脚本存 UTF-8 **带 BOM**；或发布脚本**纯 ASCII** |
| G6 | **BepInEx 日志是缓冲异步刷盘（约 2 秒一次）** | 用脚本读日志驱动自动化测试时必须等够时间 |
| G7 | **`BepInPlugin` 版本号含字母 → 静默跳过整个插件** | 只用纯数字四段；构建脚本里加守卫 |
| G8 | **`BepInPlugin` 版本必须与 `.csproj` 的 `<Version>` 一致** | 构建脚本里校验，不一致直接 exit 1 |
| G9 | **`List.Sort` 比较函数不满足传递性 → 结果任意且不报错** | 严格字典序，不许「近似相等」分支 |
| G10 | **世界坐标 ≠ 屏幕像素** | 先 `WorldToScreenPoint` 换算再分档 |
| G11 | **界面重扫不能定时**（激活按钮后 0.35 秒重扫会撞上场景销毁 → **无 C# 异常的原生崩溃**） | 只扫「下一帧」+ 场景稳定门禁 |
| G12 | **找特定控件别用词边界正则**（`\b(exit|quit)\b` 对 `ExitButton` / `QuitGame` 两头都错） | 拿实查到的对象名**全等比较** |

### IL2CPP 专属（三类「静默失败」，全部不报错）

| # | 陷阱 | 正确做法 |
|---|---|---|
| I1 | **`s.transform is RectTransform` 恒为 `false`，`as Toggle` 恒为 `null`** | Il2CppInterop 给的是包装对象，必须走 `TryCast<T>()` |
| I2 | **托管数组传给原生方法会被拷贝，写不回来** | 用 `Il2CppStructArray<Vector3>` |
| I3 | **猜对象名**（`GameObject.Find("QTEPanel")`） | 引用游戏自己的类型 + `FindObjectOfType`（类型引用是**惰性解析**的） |

### 第 4–7 作新增（G13–G36，摘要；全文见流水线 §5.4）

| # | 陷阱 | 正确做法 |
|---|---|---|
| G13 | **补丁方法写在嵌套类里** → `PatchAll` 静默不挂载，日志还打印「补丁已应用」 | 补丁方法直接写在 `Patches` 类；启动逐个打印已挂载方法 |
| G14 | **挂载 ≠ 命中**：`GetPatchedMethods()` 只证明 detour 装了 | 每个补丁打命中计数 / 首次命中日志 |
| G15 | **补返回 UniTask / Task / 迭代器 / 非 blittable 的方法** → `MethodAccessException`，剧情永久卡住 | 补丁前查返回类型，只补 `void` 或简单可 blittable 类型 |
| G16 | 反编译里的 UI 分支**运行时可能根本不存在** | 可达性以运行时探针实例为准，不以反编译分支为准 |
| G17 | 游戏自己停 `Update` 时插件也停 → 热键/朗读全失灵 | 双通道驱动 + `frameCount` 去重 + 心跳文件 |
| G18 | 一个补丁点抛异常拖垮整帧 | 每帧逐模块 `try/catch`，异常单次落盘 |
| G19 | 非 ASCII 路径 / 同名重载 / `nameof` 私有成员 | 重载显式 `new Type[]{…}`；避免 `nameof` 私有成员；路径先校验 |
| G20–G24 | 后台误触、新 Input System 只认全局键、合成输入游戏不认、等待输入态是禁区 | 见流水线 §5.4.2（含 `KeyInputAllowed` 焦点门） |
| G25–G28 | 未激活子树的标签、alpha 阈值不统一、`NameAlias` 大小写重复键、逃生入口被隐藏 | 见流水线 §5.4.3 |
| G29–G33 | 用「看起来像」的 bool 当证据、配置无读取点、发行版没有调试设施、字符串先打印再信、冻结层语义漂移 | 见流水线 §5.4.4 |
| G34–G36 | 性能改动没先测量、日志全绿却无取证、历史已提交的大文件 | 见流水线 §5.4.5 |

### 第 8–10 作新增（G37–G60，摘要；全文见流水线 §5.5–§5.7）

| # | 陷阱 | 正确做法 |
|---|---|---|
| G37 | 非 Unity 引擎**不自动加载插件**；改归档按哈希重建会**静默丢条目** | 先做「引擎是否加载插件」判定与反向证据；改归档验收 = 条目集合+顺序 + 两套注入器产物逐字节一致 |
| G38 | 界面重扫触发集合写成「每帧」或「定时」 | 只在进模式/激活/语言变化时重扫，并补 +150/+400/+700ms 延迟重扫 |
| G39 | 标签内置表与玩家 ini 漂移 | 双语/多语言标签分开维护；ini 只做覆盖，缺失回退内置表 |
| G40 | 调试通道随发行件出厂 | 编译期关闭 + 发布件 `grep` 调试入口，命中断构建 |
| G41 | 自动化输入直接连点 | 先「试推」3 下（> 双击间隔），文本不动就中止 |
| G42 | PS 5.1 把全角标点当续行 | 注释结尾禁用全角标点；`.ps1` 必须 UTF-8 BOM |
| G43 | `7z -w` 相对路径返回成功但产物 32 字节 | 压缩后断言大小/条目数，不用「退出码 0」当成功 |
| G44 | 32 位游戏配 x64 DLL 静默不加载 | `/MACHINE:X86` + PE `0x014C` 断言；架构选择硬失败 |
| G45 | 安装器/辅助二进制无法从仓库重建 | 安装器、注入器、桩 DLL 必须源码在库、发布件可复现 |
| G46–G55 | 脚本型引擎（Ren'Py）：钩子存在≠被调用、时序错拍静默失效、Keymap 无参、键名必须 `compile_event`、焦点表每轮重建、`Bar` 不是 `Button` 等 | 见流水线 §5.6；`lint_patch.py` 12 条断言 + `check_boot.py` 八条正向证据 |
| G56–G60 | 跨引擎测试：假对端、里程碑长跑、稳定性采样、点击命中闭环、虚拟鼠标注入 | 见流水线 §5.7（来源：第 10 作，只取方法学，不采纳其路线） |

### 三条不许越过的红线

> **1. 无障碍层绝不能扩大可达范围。**
> 语义是「把本来能看到/能操作的东西，用朗读与键盘**等价地**呈现」，不是「顺手加功能」。
>
> - **限时选择的倒计时只能拉长，不能取消** —— 到点会走这一批最后一条的
>   `ToNumber`，也就是「什么都不做」的沉默分支。**取消 = 删掉一个剧情分支。**
> - **不可用的选项补丁故意不点** —— 游戏把该项标成不可用，点它 = 越过游戏自己的分支控制。
> - **剧透闸门** —— 无障碍朗读会「读出」视觉上一闪而过的信息，
>   必须与正常玩家在同一时刻获得同一信息。
>
> **2. 发布前必须验证「关掉补丁时游戏本身行为不变」**（测试问卷第 8 节）。
>
> **3. 不得把「导航模式」作为新作的默认交互形态。** 新作的界面键盘能力必须做在游戏自己的
> 输入 / 焦点 / 动作函数上（A / B / C 三路线见第 0 条纪律）；`UiNav` 的 Tab 模式只是老作遗留、
> 默认关闭。外挂形态即使没有扩大可达范围也不合格 —— 它已经破坏了「像游戏本身就有」这条底线。

---

## 构建与打包（`build/`）

构建脚本流程（5 步，照抄骨架）：

```
1/5  检查游戏目录（找不到 <Game>.exe 就 exit 1，提示用 -GameDir 指定）
2/5  获取 BepInEx（本机 dl\ 缓存 → 跨仓库缓存 CacheDir → 联网下载）
3/5  获取 nvdaControllerClient.dll（x64）
4/5  编译 + ★发布前守卫
5/5  组装 package\
```

**★发布前守卫（三条，必须保留）**：

1. `BepInPlugin` 版本号必须是合法 `System.Version`（否则 BepInEx 静默跳过整个插件）
2. `BepInPlugin` 版本必须等于 csproj 的 `<Version>`
3. `dotnet build -c Release -v minimal -nowarn:MSB3277 -p:<Game>GameDir="$GameDir"`

**两条打包红线**：

- **绝不要用 `Compress-Archive`** —— Windows PowerShell 5.1 会委托给
  .NET Framework 的 `ZipFile.CreateFromDirectory`，它用 `Path.DirectorySeparatorChar`
  生成条目名，于是每个条目都是 `BepInEx\core\某个.dll` 这种反斜杠形式。
  ZIP 规范要求 `/`；Windows 资源管理器和 7-Zip 容忍反斜杠，
  **Linux/macOS 的 `unzip` 不容忍** —— 会解出一堆名字里带反斜杠的平铺文件。
  用 `makezip.ps1` 手工构造条目。
- `nvdaControllerClient.dll` **同时放两处**：`BepInEx\plugins\` **和包根**
  —— Mono 的 `DllImport` 会**先查应用目录**。

**不分发**：`BepInEx\interop` / `unity-libs`（首次运行时按本机游戏自动生成）、
`BepInEx\config\<guid>.cfg`（玩家自己的配置）。

---

## 尚未验证的部分（诚实纪律）

**本仓库的结论全部是静态的源码层结论。没有一行代码在游戏里跑过。**
（第 4–7 作里标注「已实机」的结论来自那些补丁仓库的实机记录，本仓库只是引用与固化；
引用处未标注「已实机」的，均按未验证处理。）

| 做过的验证 | 怎么做的 | 证明了什么 |
|---|---|---|
| 平台层**无游戏类型依赖** | `tools/compile_check.ps1`：编译 `platform/` + `contract/` 时**不引用 `Assembly-CSharp`** | **已跑通：0 错误 0 警告** ⇒ 平台层确实只依赖 UnityEngine / TMPro / BepInEx |
| 平台层**无 `Plugin.` 引用** | 组装脚本断言 + `compile_check.ps1` 静态检查 | 接口确实已经全部改指 `A11yHost` |
| 平台层**能挂上逐作 partial** | 用一份最小 `UiNav.Game.cs` 占位实现参与编译 | partial 拆分的接口是完整的 |
| 三作差异矩阵 | 对 `main` 克隆后按 SHA256 逐文件比对 + 归一化 `namespace` 后 `diff -U0` | 见流水线 §1.1 |
| `tools/new_game.py` 能生成干净的骨架 | 两条路线各生成一套：mono 41 / il2cpp 42 个文件（含按路线 4/5 份许可证）；结构冒烟通过（必备文件、csproj XML、真实 `NameAlias` 查重、无占位符/ROUTE 标记）；负向用例（别名重复、删 `GlobalKeys.cs`、清单漂移）均被拒绝 | 骨架生成这一环是通的；但**没有游戏目录，未跑 `dotnet build`** |
| `tools/assemble_from_sources.py` 可复现 | 源仓库处于组装时的提交，重跑一遍后 `git status` 为空 | `licenses/` 重跑后逐字节一致、`git status` 为空；`platform/` 自 0.2.0.0 起有手工演进（`Repeat.cs`、争渡后端、注释更正），默认不重生成，要重生成才加 `--refresh-platform`；`build/`、`probe/`、`templates/probe/` 已按新作通用化、改为手工维护，要重生成才加 `--refresh-generated` |
| `platform/Zdsr.cs` 的选路与失败路径 | `tools/zdsr_selftest/run.ps1`：桩 ZDSRAPI DLL 造出「DLL 不在 / 未授权 / 可用 / 掉线」，71 条断言（0.2.0.0 时 64 条，0.2.1.0 增至 71） | 判据确实是 `GetSpeakState ∈ {3,4}`，未授权时**不会**被 `Speak()==0` 骗过 |
| `platform/Hotkey.cs` 的按键解析 | 同上（20 条断言，Unity 的 `Input` 不参与） | `Alt+Shift+F9` 这类写法可用；`"0"` 这类 G3 陷阱被拒绝 |
| 争渡安装目录能被自动找到 | 同上：`RegistryInstallDirs()` 读真实注册表 | 本机返回 `C:\Program Files (x86)\zdsr\zdsr`（`DisplayName=争渡读屏`） |
| 旧 dll 不会卡死玩家 | 同上：第一份桩 `InitTTS` 固定返回 1，第二份正常 | 自动落到第二份；全都不匹配时给出可读原因 |
| 争渡**真的出声** | 宿主程序直接编译 `platform/Speech.cs`+`Zdsr.cs` 对着真争渡说话，外部轮询 `GetSpeakState()` | 阳性：走争渡时 12/12 采样为 **3（正在朗读）**；阴性对照：同一句走 SAPI 时全程 **4（空闲）** |
| 切换顺序（真环境） | 同一宿主调 `CycleAvailable()` 六次（NVDA 在跑、争渡已授权） | `争渡 → SAPI → 自动 → …` 且每次落盘；**从自动起第一下就到争渡** |

> `templates/game/UiNav.Game.cs.template` 与 `templates/probe/ProbePlugin.cs.template`
> 里仍带着上一作的类型名与成员：它们是**换作时的示例片段**，不是能直接编译的成品 ——
> 新作必须把这些类名/成员改写成本作的（骨架生成后 `UiNav.Game.cs` 需要按本作重写）。

| **没做过的验证** | 说明 |
|---|---|
| 平台层在游戏里跑起来 | 需要实机 + 读屏软件，见 `docs/templates/测试问卷.md` |
| `build/`、`probe/` 脚本**真能跑通** | **没有**在任何一个新作上试过（需要游戏目录 + BepInEx + 实机） |
| 「取最完整的一份」在 Mono 与 IL2CPP 两条路线上都成立 | 只是源码合并，**不等于**在任意一作上编得过、跑得起来 |
| `UiNav` 的 partial 拆分没有行为改变 | 拆法是机械的（可见性一个都没动），但**没有实机回归** |
| **游戏里那一声是不是争渡念的** | 争渡作为读屏本身也在念东西，从进程外无法把某句话归因到它。目前是「宿主测试证明通路真出声」＋「游戏内日志证明后端切到了争渡」两段拼起来 |
| 修饰键写法在游戏里真按过 | 只在解析层与宿主里验过；`Alt+Shift+F9` 没在游戏里按过 |
| `GlobalKeys` 的全局按键在游戏里真按过 | 只做了编译与静态语义检查（`compile_check` 0/0）；`GetAsyncKeyState` 的「按下沿自算」「+ 号只认主键盘」需要在实机里按一遍，见 CHANGELOG 0.2.3.0 |
| `Hotkey` 的 `=` / 全角「＝」映射 | 只在解析层与 `zdsr_selftest` 里验过；**没在游戏里按过** |
| `A11yHost.KeyInputAllowed` 焦点门 | 只做了编译与静态语义检查；「焦点切换不幽灵触发」「异常 fail-open」**未实机** |
| UI Toolkit 的三条 L3 补法 | 来自 aliya / justlilith 的实机结论，本仓库只做文档化，**未在框架侧复现** |
| 逐作升级 8 步（§6.5） | 由 4 作经验总结，**未作为完整流程走过一遍** |
| 发行包十二项自检 | 脚本按 4 作教训重写，**尚未在任一作上真打一次包验证** |
| 非 Unity 三条路线（KiriKiri Z / Ren'Py / NVDA 双进程） | 只做了文档化与路线判定；**没有在本仓库复现过**。第 8 作自己也只到「代码 + 自检，未实机」；第 10 作只取方法学 |
| 跨引擎纪律（§5.5–§5.7） | 来自对三个新仓库的只读审计与作者自述，**未在本机跑过任何一条** |
| **第 0 条纪律的 A/B/C 判定** | 对每个新作逐界面做「不装补丁」的纯键盘全流程实测，结论写进 `docs/交互形态判定.md` | **尚未对任何新作执行**；本仓库目前只有判定标准、判定模板与生成器冒烟 |
| **新作骨架默认关闭 `UiNav`** | 0.2.7.0 生成器结构冒烟：断言 `CfgMenuNav=false`、README / 安装说明不含「Tab 进入导航模式」、判定文档存在 | **只做了生成器冒烟**；未在真实新作上跑界面操作，也未与老作默认值做逐字节回归 |

> 按流水线 §6 P4 的**诚实纪律**：CHANGELOG 里明确标注「尚未实机复测」的条目是允许的，
> 把未验证的东西标成已验证是**不允许**的。

---

## IP 与合规

### 证据的 IP 红线（流水线 §6 P1 原文）

> 本仓库只放**不含剧本文本**的证据。
>
> 游戏截图与含台词原文的会话日志**故意不入库** —— 画面本身就是游戏美术资源，
> `[朗读]` 日志行就是剧本原文。仓库的「不包含任何游戏资源」必须**字面成立**。

推论（必须遵守）：

- 探针插件的 Harmony 钩子**不记录任何台词文本**，只写类型名、方法名、对象名与长度；
  场景树遍历里的控件文字由 `ProbePlugin.DumpUiText` 单独控制，**默认关闭**，
  打开后也只写前 60 字，分享日志前必须删掉 `text=` / `legacyText=`
- `[朗读]` 诊断日志的产出物（`LogOutput.log`）**不得入库**
- 需要复核原始日志时，在本机按 README「如何复现分析」重跑，**不提交**

### 合规

发布包里除了自己的插件 DLL，还有十来个第三方二进制（BepInEx、UnityDoorstop、
HarmonyX、Mono.Cecil、MonoMod、NVDA Controller Client）。
**BepInEx 官方 zip 里一个许可证文件都不带**，所以这些得自己列。
完整清单与范例见 `licenses/THIRD-PARTY-NOTICES.example-*.txt`；其中
**争渡读屏的 `ZDSRAPI.dll` / `ZDSRAPI_x64.dll` 是专有软件**，不属于 MIT / LGPL 任何一项，
本仓库也不随附。若你在发布包里放一份兜底副本，请先自行确认已获授权，并按范例里的争渡单列项
把它单列进 `THIRD-PARTY-NOTICES.txt`。

**一条容易记反的事**：

> **BepInEx 5 是 MIT，BepInEx 6 才是 LGPL-2.1。**
> 同一个仓库，`master` 分支是 v6、`v5-lts` 分支是 v5，凭印象很容易记反。

**LGPL 组件怎么合规**：`winhttp.dll`（UnityDoorstop）与
`nvdaControllerClient.dll`（NVDA Controller Client）以 LGPL-2.1 授权，
二者都以**未经修改的独立动态库**形式随包分发，既没改它们、也没静态链接进自己的程序集 ——
即 LGPL-2.1 第 6(b) 条所说的「使用共享库机制」，因此**不触发源码分发义务**，
但仍须随包附上许可证全文 + 显著声明 + 源码获取途径。

---

## 许可

本仓库**除 `licenses/` 之外的全部内容**（`platform/`、`contract/`、`templates/`、`build/`、`probe/`、`tools/`、`docs/`）
由本项目的维护者编写，供制作同类无障碍补丁时复用，采用 [MIT 许可](LICENSE) 发布；
附加的署名**请求**（不是条件）、非官方声明与免责条款见 [NOTICE.md](NOTICE.md)。

`licenses/` 下是**第三方组件**的许可证文本，版权归各自作者所有；
其中 `THIRD-PARTY-NOTICES.example-*.txt` 是三作的原样范例，
**逐作发布时必须重写**（组件清单与版本不同）。

**本仓库不含任何游戏资源、不含任何游戏的剧本原文，也不含反编译生成的完整代码文件（含类型定义与方法体）。**
（仓库里出现的方法名 / 类名 / 字段名与调用序列，是说明补丁点与论证行为所必需的互操作事实，不属于反编译产物。）

简要说明：

- **可自由使用、修改、再分发**（含商用）。MIT 唯一的强制义务是**保留版权声明与许可全文**；
  至于标注出处（本仓库地址与作者 Nornageste-mh）、修改后注明「已修改」，那是**请求**而非条件
  （见 NOTICE.md 第 1 节）。无论是否标注，都不要让人误以为修改版出自原作者。
- **本项目为非官方第三方工具**：本仓库是独立开发的通用无障碍框架（视觉小说读屏补丁的平台层与契约层），不是任何一款游戏的补丁，与任何游戏开发商、发行商均无隶属关系，未获其授权或背书。本仓库不含任何游戏资源、剧本原文或反编译产物（方法名 / 类名等说明补丁点所必需的**互操作事实**不属于反编译产物）。
- **按「现状」提供，不承担任何责任**：因使用本软件导致的游戏存档损坏、游戏崩溃、
  账号受限、或与游戏厂商及任何第三方产生的争议与索赔，作者与贡献者均不负责。
  是否使用请自行判断并自担风险。

第三方组件的许可与出处详见 [NOTICE.md](NOTICE.md)。

---

## 相关仓库

| 仓库 | 技术栈 | 作为什么参考 |
|---|---|---|
| [TransparentHerForAccessibility](https://github.com/Nornageste-mh/TransparentHerForAccessibility) | Mono / BepInEx 5 | **最成熟**（v0.5.9.0）；其「界面导航引擎」是第 0 条纪律之前的形态，只作遗留参考，**不是新作模板** |
| [TheNOexistenceNForAccessibility](https://github.com/Nornageste-mh/TheNOexistenceNForAccessibility) | **IL2CPP** / BepInEx 6 | IL2CPP 路线唯一参考；构建/发布/合规最完备 |
| [BelfryForAccessibility](https://github.com/Nornageste-mh/BelfryForAccessibility) | Mono / BepInEx 5 | 结构最新；最接近「新作起步形态」 |
| aliya_a11y（《彼方的她》，本地仓库） | Mono / BepInEx 5 | **UI Toolkit 零 `Selectable`** 的导航路线；Harmony 嵌套类/重载陷阱 |
| [JustLilithForAccessibility](https://github.com/Nornageste-mh/JustLilithForAccessibility) | **IL2CPP** / BepInEx 6 | 0.2.x 平台实战；`NameAlias` 大小写重复键；虚拟控件桥与 keepalive |
| [ManosabaForAccessibility](https://github.com/Nornageste-mh/ManosabaForAccessibility) | **IL2CPP** / BepInEx 6 | 平台与 0.2.4.0 仅 5 行差；测试分层、低性能档、输入后端判定 |
| [MeiKongForAccessibility](https://github.com/Nornageste-mh/MeiKongForAccessibility) | Mono / BepInEx 5 | 旧平台（0.1.1.0）升级样本；`Repeat.Push` 语义反转；包合规教训 |
| [SenrenBanka-For-Accessibility](https://github.com/Nornageste-mh/SenrenBanka-For-Accessibility) | **KiriKiri Z** / 原生 C++ | 引擎不加载插件时的唯一路线：改 `data.xp3`、无控件导航、32 位双保险（**未实机**） |
| [OurBriefEternityForAccessibility](https://github.com/Nornageste-mh/OurBriefEternityForAccessibility) | **Ren'Py 8.6** | 脚本运行时钩子时序；静态断言 + 启动正向证据的完整样本 |
| [SisterOtherParanoiaForNVDA](https://github.com/Nornageste-mh/SisterOtherParanoiaForNVDA) | Unity + NVDA 双进程 | **反例**（不采纳路线）；假对端探针/长跑/稳定性采样方法学 |

> 本仓库是**这些作品的公共部分**，**不是任何一款游戏的补丁**，装进游戏不会有任何效果。
> 第 4–7 作的逐作细节见 [`docs/实践仓库经验-第4至7作.md`](docs/实践仓库经验-第4至7作.md)，
> 第 8–10 作（跨引擎）见 [`docs/实践仓库经验-第8至10作.md`](docs/实践仓库经验-第8至10作.md)。
> 另有两个非补丁的读屏项目（`Aurora-Reader`、`TextToEmail`）不纳入本流水线，原因见后一份文档 §4。
