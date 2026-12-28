# Unity 模组技术参考

本页帮助定位 Unity 加载器、Harmony 和语音的接入边界，共用[中文主约束](project-rules.zh-CN.md)和 [Unity 专有规则](engines/unity-rules.zh-CN.md)。具体版本、API 与依赖须在当前官方资料、活动源码和运行日志中复核。Mono 样板为 `templates/melonloader/`、`templates/bepinex/`；IL2CPP 有独立的 `templates/bepinex-il2cpp/`。

## MelonLoader 与 BepInEx

两者负责加载模组并提供生命周期、日志与依赖环境。选择前确认游戏是 Mono 还是 IL2CPP、位数、精确 Unity 版本、加载器构建和可恢复的原版启动基线。不要把 MelonLoader 的 `MelonMod` 生命周期或输出目录套到 BepInEx 的 `BaseUnityPlugin` 项目。

使用对应的 `csproj.template` 与 `Main.cs.template`，按实际日志设置程序集引用、插件标识和游戏匹配条件。BepInEx Mono 的 BaseUnityPlugin／Awake 与 IL2CPP 的 BasePlugin／Load 不互换，代理程序集和注册要求按当前 SDK 核实。模板占位值必须替换；能构建说明类型解析通过，不能证明游戏已加载或读屏器已发声。

入口只初始化语音、本地化、日志和已确认的模块，并转发场景或页面事件。页面业务逻辑放在独立 Handler。Unity 的输入边沿若必须从帧回调读取，可由一个路由派发给当前 owner；不要把每个 Handler 的逐帧 `Update()` 当作默认架构。

## Harmony Patch

在安装 Patch 前，记录当前版本的程序集、类型、**完整方法签名**、参数、静态／实例、调用时机和原始行为摘要。`Prefix` 在原方法前运行，`Postfix` 在原方法后运行；任何跳过原方法的做法都可能改变游戏行为。优先只转发已确认事件，不在 Hook 里进行昂贵遍历或未经玩家确认的动作。

Patch 能注册仅证明签名与加载阶段容许注册，还要用定向日志确认目标页面的真实路径命中。IL2CPP DummyDll 若没有方法体，不可据此推断原生实现。接口不明或版本变化时在 `docs/reverse-engineering/unknowns.md` 留痕。

IL2CPP 另核对同址方法别名、真实实例、短函数／尾跳、参数封送与实际跳板。工具选择、Ghidra 数据库复用、运行时 interop 来源链，以及用 CDB／WinDbg 分析崩溃和卡死的方法见 [逆向与排错指南](il2cpp-reverse-engineering-guide.zh-CN.md)；普通异常捕获不能证明原生补丁安全。

## 游戏文本和 UI

Unity 常见的 Text、TextMeshProUGUI、Button、Toggle、Slider、InputField 与 ScrollRect 可帮助定位活动控件。控件存在不意味着它是玩家当前焦点，也不意味着 `GameObject.name` 是可朗读标签。优先读游戏本地化后的 UI 或当前数据模型；私有字段需要证据时参见 `unity-reflection-guide.md`。

页面关闭、切换分类、列表重建或切场景后，缓存的组件引用可能失效。可缓存稳定解析结果和资源索引；名称、血量、价格、库存、可用状态等动态值必须重新读取。空值和边界错误要记录并给玩家本地化反馈。

## Tolk 与读屏器

`ScreenReader.cs.template` 与 shared/SpeechQueue 封装 Tolk 的加载、输出、停止和退出。[官方头文件](https://github.com/ndarilek/tolk/blob/master/src/Tolk.h)的 C 调用约定、宽字符和布尔封送必须与选定构建一致；加载与卸载由同一语音线程拥有。按游戏位数选择库及依赖，在实际读屏器中验证发声、打断、排队和重进。工作区九文件优化版 Tolk 的发布清单见[中文主约束](project-rules.zh-CN.md)与 `distribution-guide.md`。

应用队列限制为 128 项，中断／停止清除待提交的旧消息；FIFO 提交和 `interrupt=false` 都不保证后端会等上一句播完。已经进入的原生调用不能被托管队列强行终止。Prism 的固定版本 ABI、独立 DLL 选择与退出路径见[可选方案](speech/prism.zh-CN.md)和[样板说明](../templates/speech/prism/README.zh-CN.md)，不强制迁移。

若目标游戏使用进程外 Helper、不同平台语音服务或 UE4SS 原生模块，需要重新核对进程、ABI、线程和失败恢复；不要直接移植本页的 Unity DLL 路径。

## 最小排错顺序

1. 比较原版、仅加载器、最小模组和完整模组能否启动。
2. 查活动加载日志、插件标识、依赖位数和实际部署文件哈希。
3. 确认当前页面 owner、输入链、Patch 真实命中以及语音服务实际输出。
4. 一轮只验证一个未知问题，记录会话号；没有玩家正式操作反馈时不标记功能可用。

如需旧版 Unity 或多语言项目的具体约束，分别查 `legacy-unity-modding.md` 与 `localization-guide.md`。

## 自定义原生游戏的另行入口

普通 C／C++ 游戏按[原生规则](engines/native-rules.zh-CN.md)、[工具／代理／ABI 指南](native-engine-modding-guide.zh-CN.md)与[UI／输入结算指南](native-ui-input-guide.zh-CN.md)取证。三工程经验包括 Ghidra 与随附工具分层、资源补丁层、完整 GFx 按键和进程外 Helper；它们不是本页 Unity／Harmony 样板的直接替换。IL2CPP 仍使用前述独立专题。
